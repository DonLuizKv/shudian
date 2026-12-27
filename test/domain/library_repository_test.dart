import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/history_entry.dart';
import 'package:shudian/data/model/work.dart';
import 'package:shudian/data/storage/history_log.dart';
import 'package:shudian/data/storage/library_store.dart';
import 'package:shudian/domain/library_repository.dart';

void main() {
  late Directory dir;
  var now = DateTime.utc(2026, 12, 28, 10);
  DateTime clock() => now = now.add(const Duration(minutes: 1));

  Future<LibraryRepository> open() => LibraryRepository.open(dir, clock: clock);

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shudian_repo_');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('a new work is saved and survives reopening', () async {
    final repo = await open();
    final work = await repo.createWork(
      kind: WorkKind.anime,
      title: '  Frieren  ',
      tags: ['fantasía', ' Fantasía ', ''],
    );
    expect(work.title, 'Frieren');
    expect(work.tags, ['fantasía']);
    await repo.close();

    final again = await open();
    expect(again.work(work.id)!.title, 'Frieren');
    expect(again.library.seq, 1);
  });

  test('an edit writes only what changed, never the whole library', () async {
    final repo = await open();
    final a = await repo.createWork(kind: WorkKind.manga, title: 'Vagabond');
    await repo.createWork(kind: WorkKind.manga, title: 'Monster');
    await repo.updateWork(
      a.copyWith(progress: a.progress.copyWith(current: 12, total: 327)),
      message: 'Buen arco',
    );
    final lines = await File('${dir.path}/history.jsonl').readAsLines();
    expect(lines, hasLength(3));
    final last = jsonDecode(lines.last) as Map<String, dynamic>;
    expect(last['op'], 'set');
    expect(last['field'], 'progress');
    expect(last['new'], {'unit': 'chapter', 'current': 12, 'total': 327});
    expect(last['msg'], 'Buen arco');
    expect(lines.last, isNot(contains('Monster')));
    expect(lines.last, isNot(contains('Vagabond')));
  });

  test('an edit without changes records nothing', () async {
    final repo = await open();
    final a = await repo.createWork(kind: WorkKind.manga, title: 'Vagabond');
    expect(await repo.updateWork(a), isEmpty);
    expect(repo.library.seq, 1);
  });

  test('history written but library not saved is replayed on open', () async {
    final repo = await open();
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Mushishi');
    await repo.close();

    // Simulates a crash after the history line and before saving.
    await HistoryLog(dir).append([
      HistoryEntry(
        seq: 2,
        at: DateTime.utc(2026, 12, 29),
        op: HistoryOp.set,
        work: work.id,
        field: 'status',
        oldValue: 'planned',
        newValue: 'completed',
      ),
    ]);

    final again = await open();
    expect(again.work(work.id)!.status, WorkStatus.completed);
    expect(again.library.seq, 2);
    // The recovered state is saved, so it does not depend on the replay.
    final saved = await LibraryStore(dir).load();
    expect(saved.seq, 2);
  });

  test('edits not yet saved to the library are kept by the history', () async {
    final repo = await LibraryRepository.open(
      dir,
      clock: clock,
      saveDelay: const Duration(hours: 1),
    );
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    await repo.updateWork(work.copyWith(status: WorkStatus.completed));
    // Never flushed: library.json.gz was not written yet.
    expect(File('${dir.path}/library.json.gz').existsSync(), isFalse);

    final again = await open();
    expect(again.work(work.id)!.status, WorkStatus.completed);
  });

  test('the history of a work lists its changes in order', () async {
    final repo = await open();
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Mushishi');
    final other = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    await repo.updateWork(work.copyWith(status: WorkStatus.inProgress));
    await repo.updateWork(other.copyWith(status: WorkStatus.dropped));
    await repo.updateWork(
      repo.work(work.id)!.copyWith(status: WorkStatus.completed),
    );
    final history = await repo.historyOf(work.id);
    expect(history.map((e) => e.op), [
      HistoryOp.create,
      HistoryOp.set,
      HistoryOp.set,
    ]);
    expect(history.last.newValue, 'completed');
  });

  test(
    'restoring a value is a new change that points to the old one',
    () async {
      final repo = await open();
      final work = await repo.createWork(
        kind: WorkKind.anime,
        title: 'Mushishi',
        rating: 8,
      );
      final [change] = await repo.updateWork(work.copyWith(rating: 6.5));
      final [restored] = await repo.restore(change.seq);
      expect(repo.work(work.id)!.rating, 8);
      expect(restored.restoredFrom, change.seq);
      expect(restored.oldValue, 6.5);
      expect(restored.newValue, 8);
      expect((await repo.historyOf(work.id)).length, 3);
    },
  );

  test('a deleted work can be restored', () async {
    final repo = await open();
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    await repo.deleteWork(work.id);
    expect(repo.work(work.id), isNull);
    final history = await repo.historyOf(work.id);
    await repo.restore(history.last.seq);
    expect(repo.work(work.id)!.title, 'Aria');
  });

  test('a message can be added to an earlier change', () async {
    final repo = await open();
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    final [change] = await repo.updateWork(
      work.copyWith(status: WorkStatus.paused),
    );
    await repo.addNote(change.seq, 'Lo retomo en verano');
    final history = await repo.historyOf(work.id);
    expect(repo.messageOf(change, history), 'Lo retomo en verano');
    // The note does not change the card.
    expect(repo.work(work.id)!.status, WorkStatus.paused);
  });

  test('rereads restart progress and are recorded', () async {
    final repo = await open();
    final work = await repo.createWork(
      kind: WorkKind.manga,
      title: 'Yotsuba',
      status: WorkStatus.completed,
      progress: const Progress(
        current: 110,
        total: 110,
        unit: ProgressUnit.chapter,
      ),
    );
    await repo.startReread(work.id);
    var now = repo.work(work.id)!;
    expect(now.rereads, hasLength(1));
    expect(now.progress.current, 0);
    expect(now.status, WorkStatus.inProgress);
    await repo.finishReread(work.id);
    now = repo.work(work.id)!;
    expect(now.rereads.single.finishedAt, isNotNull);
    expect(now.status, WorkStatus.completed);
  });

  test('comments are dated entries that can be edited and deleted', () async {
    final repo = await open();
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    final c = await repo.addComment(work.id, 'Muy tranquila.');
    await repo.editComment(work.id, c.id, 'Muy tranquila, ideal de noche.');
    var comments = repo.work(work.id)!.comments;
    expect(comments.single.text, 'Muy tranquila, ideal de noche.');
    expect(comments.single.editedAt, isNotNull);
    await repo.deleteComment(work.id, c.id);
    comments = repo.work(work.id)!.comments;
    expect(comments, isEmpty);
  });

  test('deleting a shelf keeps its works, without that shelf', () async {
    final repo = await open();
    final shelf = await repo.createCollection('Favoritos');
    final second = await repo.createCollection('Para releer');
    expect(second.order, shelf.order + 1);
    final work = await repo.createWork(
      kind: WorkKind.anime,
      title: 'Aria',
      collectionIds: [shelf.id],
    );
    await repo.deleteCollection(shelf.id);
    expect(repo.library.collections.keys, [second.id]);
    expect(repo.work(work.id)!.collectionIds, isEmpty);
  });

  test('invalid input is refused before anything is written', () async {
    final repo = await open();
    await expectLater(
      repo.createWork(kind: WorkKind.anime, title: '  '),
      throwsArgumentError,
    );
    expect(File('${dir.path}/history.jsonl').existsSync(), isFalse);
  });

  test('thousands of works and long histories stay consistent', () async {
    final repo = await LibraryRepository.open(
      dir,
      clock: clock,
      rotateHistoryAtBytes: 64 * 1024,
    );
    final ids = <String>[];
    for (var i = 0; i < 1500; i++) {
      final w = await repo.createWork(kind: WorkKind.manga, title: 'Obra $i');
      ids.add(w.id);
    }
    for (final id in ids.take(300)) {
      await repo.updateWork(
        repo.work(id)!.copyWith(status: WorkStatus.completed),
      );
    }
    await repo.close();

    final again = await LibraryRepository.open(dir, clock: clock);
    expect(again.library.works, hasLength(1500));
    expect(again.library.seq, 1800);
    expect(again.work(ids.first)!.status, WorkStatus.completed);
    expect(Directory('${dir.path}/history').listSync(), isNotEmpty);
    expect((await again.historyOf(ids.first)).length, 2);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
