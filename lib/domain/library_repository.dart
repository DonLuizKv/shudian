import 'dart:async';
import 'dart:io';

import '../data/backup/shudian_export.dart';
import '../data/changes.dart';
import '../data/ids.dart';
import '../data/model/collection.dart';
import '../data/model/enums.dart';
import '../data/model/history_entry.dart';
import '../data/model/library.dart';
import '../data/model/settings.dart';
import '../data/model/work.dart';
import '../data/storage/history_log.dart';
import '../data/storage/library_store.dart';
import 'import_changes.dart';

/// The only way the app changes the library.
///
/// Every change becomes history entries. They are written to the history
/// first, then applied in memory. The new state is saved to
/// `library.json.gz` a moment later ([saveDelay]), so a burst of edits
/// writes it once. If the app dies before that, [open] replays the entries
/// the saved state is missing. [flush] saves at once (the app calls it
/// when it goes to the background).
class LibraryRepository {
  LibraryRepository._(
    this._store,
    this._history,
    this._library,
    this._clock,
    this.saveDelay,
  );

  final LibraryStore _store;
  final HistoryLog _history;
  final DateTime Function() _clock;
  final Duration saveDelay;
  Library _library;
  bool _dirty = false;
  Timer? _saveTimer;

  /// Writes run one after another, in the order they were asked for.
  Future<void> _queue = Future.value();
  final _changes = StreamController<Library>.broadcast();

  /// History by work, loaded the first time it is asked for.
  Map<String, List<HistoryEntry>>? _historyByWork;

  static Future<LibraryRepository> open(
    Directory dir, {
    DateTime Function()? clock,
    int rotateHistoryAtBytes = 256 * 1024,
    Duration saveDelay = const Duration(milliseconds: 800),
  }) async {
    await dir.create(recursive: true);
    final store = LibraryStore(dir);
    final history = HistoryLog(dir, rotateAtBytes: rotateHistoryAtBytes);
    var library = await store.load();
    await history.repair();
    final pending = await history.readAfter(library.seq);
    for (final entry in pending) {
      library = applyEntry(library, entry);
    }
    if (pending.isNotEmpty) await store.save(library);
    return LibraryRepository._(
      store,
      history,
      library,
      clock ?? DateTime.now,
      saveDelay,
    );
  }

  Library get library => _library;

  /// The new library after each change.
  Stream<Library> get changes => _changes.stream;

  Work? work(String id) => _library.works[id];

  /// Records [pending] (entries with `seq` 0) as one change: same date,
  /// consecutive numbers and the optional [message] on each of them.
  Future<List<HistoryEntry>> commit(
    List<HistoryEntry> pending, {
    String? message,
  }) {
    late List<HistoryEntry> result;
    return _enqueue(() async => result = await _commit(pending, message))
        .then((_) => result);
  }

  Future<List<HistoryEntry>> _commit(
    List<HistoryEntry> pending,
    String? message,
  ) async {
    if (pending.isEmpty) return const [];
    final at = _clock().toUtc();
    var seq = _library.seq;
    final entries = [
      for (final entry in pending)
        entry.copyWith(seq: ++seq, at: at, message: message),
    ];
    // Apply first in a copy: an invalid change fails before touching disk.
    var next = _library;
    for (final entry in entries) {
      next = applyEntry(next, entry);
    }
    await _history.append(entries);
    _library = next;
    _indexHistory(entries);
    _dirty = true;
    _saveTimer?.cancel();
    // A failed delayed save stays dirty and is tried again by [flush].
    _saveTimer = Timer(saveDelay, () => _enqueue(_saveIfDirty).ignore());
    _changes.add(next);
    return entries;
  }

  /// Runs [task] after the ones already queued. A failure reaches the
  /// caller of this task only, not the ones after it.
  Future<void> _enqueue(Future<void> Function() task) {
    final run = _queue.then((_) => task());
    _queue = run.catchError((Object _) {});
    return run;
  }

  Future<void> _saveIfDirty() async {
    if (!_dirty) return;
    _dirty = false;
    try {
      await _store.save(_library);
    } catch (_) {
      _dirty = true;
      rethrow;
    }
  }

  /// Waits for the writes already asked for and saves the library now.
  Future<void> flush() {
    _saveTimer?.cancel();
    return _enqueue(_saveIfDirty);
  }

  Future<void> close() async {
    await flush();
    await _changes.close();
  }

  // Works.

  Future<Work> createWork({
    required WorkKind kind,
    required String title,
    WorkStatus status = WorkStatus.planned,
    Progress? progress,
    double? rating,
    List<String> tags = const [],
    List<String> collectionIds = const [],
    List<String> altTitles = const [],
    Cover cover = const Cover(),
    List<ExternalRef> externalRefs = const [],
    String? message,
  }) async {
    final now = _clock().toUtc();
    final work = _validate(
      Work(
        id: newId(now),
        kind: kind,
        title: title.trim(),
        altTitles: altTitles,
        status: status,
        progress: progress,
        rating: rating,
        tags: _cleanTags(tags),
        collectionIds: collectionIds,
        cover: cover,
        externalRefs: externalRefs,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await commit([
      HistoryEntry(
        seq: 0,
        at: now,
        op: HistoryOp.create,
        work: work.id,
        newValue: work.toJson(),
      ),
    ], message: message);
    return _library.works[work.id]!;
  }

  /// Saves an edited card. Only the fields that changed are recorded.
  Future<List<HistoryEntry>> updateWork(Work edited, {String? message}) {
    final current = _require(edited.id);
    final clean = _validate(edited.copyWith(tags: _cleanTags(edited.tags)));
    return commit(diffWork(current, clean), message: message);
  }

  Future<void> deleteWork(String id, {String? message}) async {
    final current = _require(id);
    await commit([
      HistoryEntry(
        seq: 0,
        at: _clock(),
        op: HistoryOp.delete,
        work: id,
        oldValue: current.toJson(),
      ),
    ], message: message);
  }

  Future<Comment> addComment(String workId, String text) async {
    final work = _require(workId);
    final comment = Comment(
      id: newId(),
      text: _requireText(text),
      createdAt: _clock().toUtc(),
    );
    await updateWork(work.copyWith(comments: [...work.comments, comment]));
    return comment;
  }

  Future<void> editComment(String workId, String commentId, String text) {
    final work = _require(workId);
    return updateWork(
      work.copyWith(
        comments: [
          for (final c in work.comments)
            c.id == commentId
                ? Comment(
                    id: c.id,
                    text: _requireText(text),
                    createdAt: c.createdAt,
                    editedAt: _clock().toUtc(),
                  )
                : c,
        ],
      ),
    );
  }

  Future<void> deleteComment(String workId, String commentId) {
    final work = _require(workId);
    return updateWork(
      work.copyWith(
        comments: work.comments.where((c) => c.id != commentId).toList(),
      ),
    );
  }

  /// Starts a reread: a new entry in `rereads`, progress back to 0 and the
  /// status "En curso", recorded together.
  Future<void> startReread(String workId, {String? message}) {
    final work = _require(workId);
    final reread = Reread(id: newId(), startedAt: _clock().toUtc());
    return updateWork(
      work.copyWith(
        rereads: [...work.rereads, reread],
        progress: work.progress.copyWith(current: 0),
        status: WorkStatus.inProgress,
      ),
      message: message ?? 'Relectura',
    );
  }

  Future<void> finishReread(String workId, {String? message}) {
    final work = _require(workId);
    final open = work.rereads.lastWhere(
      (r) => r.finishedAt == null,
      orElse: () => throw StateError('No hay una relectura abierta'),
    );
    return updateWork(
      work.copyWith(
        rereads: [
          for (final r in work.rereads)
            r.id == open.id
                ? Reread(
                    id: r.id,
                    startedAt: r.startedAt,
                    finishedAt: _clock().toUtc(),
                  )
                : r,
        ],
        status: WorkStatus.completed,
      ),
      message: message,
    );
  }

  // Collections.

  Future<Collection> createCollection(String name) async {
    final now = _clock().toUtc();
    final order = _library.collections.values.fold(
      -1,
      (max, c) => c.order > max ? c.order : max,
    );
    final collection = Collection(
      id: newId(now),
      name: _requireText(name),
      order: order + 1,
      createdAt: now,
    );
    await commit([
      HistoryEntry(
        seq: 0,
        at: now,
        op: HistoryOp.create,
        collection: collection.id,
        newValue: collection.toJson(),
      ),
    ]);
    return collection;
  }

  Future<void> renameCollection(String id, String name) {
    final current = _library.collections[id];
    if (current == null) throw StateError('No existe la colección $id');
    return commit([
      HistoryEntry(
        seq: 0,
        at: _clock(),
        op: HistoryOp.set,
        collection: id,
        field: 'name',
        oldValue: current.name,
        newValue: _requireText(name),
      ),
    ]);
  }

  /// Moves the shelves to the order of [ids].
  Future<void> reorderCollections(List<String> ids) {
    final entries = <HistoryEntry>[];
    for (final (index, id) in ids.indexed) {
      final current = _library.collections[id];
      if (current == null || current.order == index) continue;
      entries.add(
        HistoryEntry(
          seq: 0,
          at: _clock(),
          op: HistoryOp.set,
          collection: id,
          field: 'order',
          oldValue: current.order,
          newValue: index,
        ),
      );
    }
    return commit(entries);
  }

  /// Deletes the shelf. Its works stay in the library, "sin estante" if it
  /// was their only one.
  Future<void> deleteCollection(String id) {
    final current = _library.collections[id];
    if (current == null) throw StateError('No existe la colección $id');
    final entries = <HistoryEntry>[
      for (final work in _library.works.values)
        if (work.collectionIds.contains(id))
          HistoryEntry(
            seq: 0,
            at: _clock(),
            op: HistoryOp.remove,
            work: work.id,
            field: 'collectionIds',
            oldValue: id,
          ),
      HistoryEntry(
        seq: 0,
        at: _clock(),
        op: HistoryOp.delete,
        collection: id,
        oldValue: current.toJson(),
      ),
    ];
    return commit(entries);
  }

  // Export and restore.

  /// Nothing recorded yet: a fresh install.
  bool get isEmpty => _library.seq == 0;

  /// Everything, to save it in a file.
  Future<ShudianExport> exportData({Settings? settings}) async {
    await flush();
    return ShudianExport(
      library: _library,
      history: await _history.readAll(),
      exportedAt: _clock().toUtc(),
      settings: settings,
    );
  }

  /// Puts an export in an empty library as it was, history included. If
  /// its history does not match its library, only the cards are brought,
  /// as one import.
  Future<void> restoreAll(ShudianExport export) async {
    if (!isEmpty) throw StateError('La librería no está vacía');
    final history = export.history;
    var consistent = history.isNotEmpty;
    for (var i = 0; i < history.length && consistent; i++) {
      consistent = history[i].seq == i + 1;
    }
    consistent = consistent && history.last.seq == export.library.seq;
    if (!consistent) {
      await applyImport(
        ImportChanges(
          newCollections: export.library.collections.values.toList(),
          newWorks: export.library.works.values.toList(),
        ),
        message: 'Restaurado de una exportación',
      );
      return;
    }
    await _enqueue(() async {
      await _history.append(history);
      _library = export.library;
      _historyByWork = null;
      await _store.save(_library);
      _changes.add(_library);
    });
  }

  // History.

  /// Records an import as one change: new shelves, new works and updated
  /// works, all with [message].
  Future<List<HistoryEntry>> applyImport(
    ImportChanges changes, {
    required String message,
  }) {
    final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final entries = <HistoryEntry>[
      for (final c in changes.newCollections)
        HistoryEntry(
          seq: 0,
          at: epoch,
          op: HistoryOp.create,
          collection: c.id,
          newValue: c.toJson(),
        ),
      for (final w in changes.newWorks)
        HistoryEntry(
          seq: 0,
          at: epoch,
          op: HistoryOp.create,
          work: w.id,
          newValue: _validate(w).toJson(),
        ),
      for (final w in changes.updatedWorks)
        ...diffWork(_require(w.id), _validate(w)),
      for (final c in changes.updatedCollections)
        if (_library.collections[c.id] case final old? when old.name != c.name)
          HistoryEntry(
            seq: 0,
            at: epoch,
            op: HistoryOp.set,
            collection: c.id,
            field: 'name',
            oldValue: old.name,
            newValue: c.name,
          ),
    ];
    return commit(entries, message: message);
  }

  // History.

  /// Changes of one work, oldest first, with the messages added later
  /// (`note` entries) included.
  Future<List<HistoryEntry>> historyOf(String workId) async {
    await flush();
    _historyByWork ??= await _loadHistoryIndex();
    return List.unmodifiable(_historyByWork![workId] ?? const []);
  }

  /// Works no longer in the library, with the entry that removed them,
  /// most recent first. Restoring that entry brings the work back.
  Future<List<HistoryEntry>> deletedWorks() async {
    await flush();
    _historyByWork ??= await _loadHistoryIndex();
    final result = <HistoryEntry>[];
    for (final MapEntry(:key, :value) in _historyByWork!.entries) {
      if (_library.works.containsKey(key)) continue;
      final last = value.lastWhere(
        (e) => e.op != HistoryOp.note,
        orElse: () => value.last,
      );
      if (last.op == HistoryOp.delete) result.add(last);
    }
    return result..sort((a, b) => b.seq.compareTo(a.seq));
  }

  /// The message of [entry], taking into account later notes.
  String? messageOf(HistoryEntry entry, List<HistoryEntry> history) {
    final notes = history.where(
      (e) => e.op == HistoryOp.note && e.ref == entry.seq,
    );
    return notes.isEmpty ? entry.message : notes.last.message;
  }

  /// Adds (or replaces) the message of change [seq].
  Future<void> addNote(int seq, String message) async {
    final target = await _entry(seq);
    await commit([
      HistoryEntry(
        seq: 0,
        at: _clock(),
        op: HistoryOp.note,
        work: target.work,
        collection: target.collection,
        ref: seq,
        message: _requireText(message),
      ),
    ]);
  }

  /// Brings back the value change [seq] replaced (or the one it set, with
  /// [useNewValue]). It is recorded as a new change.
  Future<List<HistoryEntry>> restore(
    int seq, {
    bool useNewValue = false,
    String? message,
  }) async {
    final target = await _entry(seq);
    return commit([
      restoreEntry(_library, target, useNewValue: useNewValue),
    ], message: message);
  }

  Future<HistoryEntry> _entry(int seq) async {
    await flush();
    final found = await _history.readAfter(seq - 1);
    if (found.isEmpty || found.first.seq != seq) {
      throw StateError('No existe el cambio $seq');
    }
    return found.first;
  }

  Future<Map<String, List<HistoryEntry>>> _loadHistoryIndex() async {
    final index = <String, List<HistoryEntry>>{};
    for (final entry in await _history.readAll()) {
      if (entry.work != null) (index[entry.work!] ??= []).add(entry);
    }
    return index;
  }

  void _indexHistory(List<HistoryEntry> entries) {
    final index = _historyByWork;
    if (index == null) return;
    for (final entry in entries) {
      if (entry.work != null) (index[entry.work!] ??= []).add(entry);
    }
  }

  // Validation.

  Work _require(String id) {
    final work = _library.works[id];
    if (work == null) throw StateError('No existe la obra $id');
    return work;
  }

  static Work _validate(Work work) {
    if (work.title.trim().isEmpty) {
      throw ArgumentError('El título no puede estar vacío');
    }
    final progress = work.progress;
    if (progress.current < 0 || (progress.total ?? 0) < 0) {
      throw ArgumentError('El progreso no puede ser negativo');
    }
    return work;
  }

  static String _requireText(String text) {
    final clean = text.trim();
    if (clean.isEmpty) throw ArgumentError('El texto no puede estar vacío');
    return clean;
  }

  /// Tags without spaces around, empty ones or repeats (ignoring case).
  static List<String> _cleanTags(List<String> tags) {
    final seen = <String>{};
    return [
      for (final tag in tags.map((t) => t.trim()))
        if (tag.isNotEmpty && seen.add(tag.toLowerCase())) tag,
    ];
  }
}
