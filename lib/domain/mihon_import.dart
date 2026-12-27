import '../data/ids.dart';
import '../data/mihon/proto/mihon_backup.pb.dart';
import '../data/model/collection.dart';
import '../data/model/enums.dart';
import '../data/model/library.dart';
import '../data/model/work.dart';
import 'import_changes.dart';
import 'search.dart';

export 'import_changes.dart';

/// Provider name in [ExternalRef] for works imported from Mihon.
const mihonProvider = 'mihon';

/// Status codes of a manga in Mihon (`SManga`).
const _mihonCompleted = 2;
const _mihonPublishingFinished = 4;
const _mihonCancelled = 5;

/// One manga of the Mihon library, as Shudian sees it.
class MihonManga {
  const MihonManga({
    required this.key,
    required this.title,
    required this.read,
    required this.total,
    required this.status,
    this.coverUrl,
    this.genres = const [],
    this.categories = const [],
    this.notes,
    this.addedAt,
  });

  /// `<source id>:<url>`, unique per manga in Mihon.
  final String key;
  final String title;
  final String? coverUrl;
  final List<String> genres;

  /// Chapters read and chapters known, counted by chapter number so the
  /// same chapter from two scanlators counts once.
  final int read;
  final int? total;
  final WorkStatus status;

  /// Names of its Mihon categories.
  final List<String> categories;
  final String? notes;
  final DateTime? addedAt;
}

/// What a backup holds: the manga in the library and how many entries
/// were left out because they are not in it (only history in Mihon).
class MihonLibrary {
  const MihonLibrary(this.manga, {this.notInLibrary = 0});

  final List<MihonManga> manga;
  final int notInLibrary;
}

MihonLibrary mapMihonBackup(Backup backup) {
  // Manga list their categories by `order`.
  final categoryByOrder = {
    for (final c in backup.backupCategories) c.order.toInt(): c.name,
  };
  final result = <MihonManga>[];
  var skipped = 0;
  for (final m in backup.backupManga) {
    // Mihon leaves out `favorite` when it is true (its default).
    final inLibrary = !m.hasFavorite() || m.favorite;
    if (!inLibrary) {
      skipped++;
      continue;
    }
    final title = m.title.trim();
    if (title.isEmpty) {
      skipped++;
      continue;
    }
    final read = _distinctChapters(m.chapters.where((c) => c.read));
    final total = _distinctChapters(m.chapters);
    final finished = {
      _mihonCompleted,
      _mihonPublishingFinished,
      _mihonCancelled,
    }.contains(m.status);
    final status = read == 0
        ? WorkStatus.planned
        : finished && total > 0 && read >= total
        ? WorkStatus.completed
        : WorkStatus.inProgress;
    final added = m.dateAdded.toInt();
    result.add(
      MihonManga(
        key: '${m.source}:${m.url}',
        title: title,
        coverUrl: m.hasThumbnailUrl() && m.thumbnailUrl.trim().isNotEmpty
            ? m.thumbnailUrl.trim()
            : null,
        genres: [
          for (final g in m.genre)
            if (g.trim().isNotEmpty) g.trim(),
        ],
        read: read,
        total: total == 0 ? null : total,
        status: status,
        categories: [
          for (final order in m.categories) ?categoryByOrder[order.toInt()],
        ],
        notes: m.notes.trim().isEmpty ? null : m.notes.trim(),
        addedAt: added > 0
            ? DateTime.fromMillisecondsSinceEpoch(added, isUtc: true)
            : null,
      ),
    );
  }
  return MihonLibrary(result, notInLibrary: skipped);
}

/// Chapters with a number count once per number; chapters without one
/// (Mihon uses -1) count one each.
int _distinctChapters(Iterable<BackupChapter> chapters) {
  final numbers = <double>{};
  var unnumbered = 0;
  for (final c in chapters) {
    if (c.chapterNumber >= 0) {
      numbers.add(c.chapterNumber);
    } else {
      unnumbered++;
    }
  }
  return numbers.length + unnumbered;
}

enum ImportAction {
  /// A work not in Shudian yet.
  create,

  /// Already imported before: only the data from Mihon is brought up to date.
  update,

  /// Not imported before, but a manga with the same title exists. I decide.
  possibleMatch,

  /// Already here and nothing to bring.
  unchanged,
}

/// What to do with a possible match.
enum MatchChoice { link, createNew, skip }

class ImportItem {
  ImportItem({
    required this.manga,
    required this.action,
    this.existing,
    this.changes = const [],
  });

  final MihonManga manga;
  final ImportAction action;

  /// The work it matches, for update, possibleMatch and unchanged.
  final Work? existing;

  /// What an update or a link would change, in words.
  final List<String> changes;
}

class MihonImportPlan {
  const MihonImportPlan(this.items, {this.notInLibrary = 0});

  final List<ImportItem> items;
  final int notInLibrary;

  Iterable<ImportItem> of(ImportAction action) =>
      items.where((i) => i.action == action);
}

/// Compares the Mihon library with mine. Nothing changes until [applyPlan].
MihonImportPlan planMihonImport(Library library, MihonLibrary mihon) {
  final byRef = <String, Work>{};
  final byTitle = <String, List<Work>>{};
  for (final work in library.works.values) {
    for (final ref in work.externalRefs) {
      if (ref.provider == mihonProvider) byRef[ref.key] = work;
    }
    if (work.kind == WorkKind.manga &&
        !work.externalRefs.any((r) => r.provider == mihonProvider)) {
      for (final title in [work.title, ...work.altTitles]) {
        (byTitle[normalize(title)] ??= []).add(work);
      }
    }
  }

  final items = <ImportItem>[];
  final seen = <String>{};
  for (final manga in mihon.manga) {
    // The same manga twice in a backup is imported once.
    if (!seen.add(manga.key)) continue;
    final known = byRef[manga.key];
    if (known != null) {
      final changes = describeMihonUpdate(known, manga);
      items.add(
        ImportItem(
          manga: manga,
          action: changes.isEmpty
              ? ImportAction.unchanged
              : ImportAction.update,
          existing: known,
          changes: changes,
        ),
      );
      continue;
    }
    final sameTitle = byTitle[normalize(manga.title)];
    if (sameTitle != null && sameTitle.isNotEmpty) {
      items.add(
        ImportItem(
          manga: manga,
          action: ImportAction.possibleMatch,
          existing: sameTitle.first,
          changes: describeMihonUpdate(sameTitle.first, manga),
        ),
      );
      continue;
    }
    items.add(ImportItem(manga: manga, action: ImportAction.create));
  }
  return MihonImportPlan(items, notInLibrary: mihon.notInLibrary);
}

/// The work after taking from Mihon only what belongs to Mihon: more
/// chapters read, the number of chapters and a cover if it had none. My
/// title, status, rating, tags, shelves and comments are never touched.
Work mihonUpdate(Work work, MihonManga manga) {
  final current = manga.read > work.progress.current
      ? manga.read
      : work.progress.current;
  final total = manga.total != null && manga.total! >= current
      ? manga.total
      : work.progress.total;
  return work.copyWith(
    progress: work.progress.copyWith(current: current, total: total),
    cover: work.cover.url == null && manga.coverUrl != null
        ? Cover(url: manga.coverUrl)
        : work.cover,
  );
}

List<String> describeMihonUpdate(Work work, MihonManga manga) {
  final next = mihonUpdate(work, manga);
  final unit = work.progress.unit.plural;
  return [
    if (next.progress.current != work.progress.current)
      'Leídos: ${work.progress.current} → ${next.progress.current} $unit',
    if (next.progress.total != work.progress.total)
      'Total: ${work.progress.total ?? '?'} → ${next.progress.total} $unit',
    if (next.cover != work.cover) 'Portada añadida',
  ];
}

/// Builds the changes for the items I kept. [included] lists the items
/// to import (by key); [choices] says what to do with possible matches.
ImportChanges applyPlan(
  Library library,
  MihonImportPlan plan, {
  required Set<String> included,
  Map<String, MatchChoice> choices = const {},
  DateTime? now,
}) {
  final at = (now ?? DateTime.now()).toUtc();
  final collectionsByName = {
    for (final c in library.collections.values) normalize(c.name): c,
  };
  var order = library.collections.values.fold(
    -1,
    (max, c) => c.order > max ? c.order : max,
  );
  final newCollections = <Collection>[];
  String collectionFor(String name) {
    final key = normalize(name);
    final existing = collectionsByName[key];
    if (existing != null) return existing.id;
    final created = Collection(
      id: newId(at),
      name: name.trim(),
      order: ++order,
      createdAt: at,
    );
    collectionsByName[key] = created;
    newCollections.add(created);
    return created.id;
  }

  final newWorks = <Work>[];
  final updated = <Work>[];
  for (final item in plan.items) {
    if (!included.contains(item.manga.key)) continue;
    final manga = item.manga;
    final ref = ExternalRef(provider: mihonProvider, key: manga.key);
    switch (item.action) {
      case ImportAction.unchanged:
        break;
      case ImportAction.update:
        updated.add(mihonUpdate(item.existing!, manga));
      case ImportAction.possibleMatch
          when choices[manga.key] == MatchChoice.link:
        final linked = mihonUpdate(item.existing!, manga);
        updated.add(
          linked.copyWith(externalRefs: [...linked.externalRefs, ref]),
        );
      case ImportAction.possibleMatch
          when choices[manga.key] != MatchChoice.createNew:
        break;
      case ImportAction.create || ImportAction.possibleMatch:
        final created = manga.addedAt ?? at;
        newWorks.add(
          Work(
            id: newId(created),
            kind: WorkKind.manga,
            title: manga.title,
            status: manga.status,
            progress: Progress(
              current: manga.read,
              total: manga.total,
              unit: ProgressUnit.chapter,
            ),
            tags: _uniqueTags(manga.genres),
            collectionIds: {
              for (final name in manga.categories) collectionFor(name),
            }.toList(),
            comments: [
              if (manga.notes != null)
                Comment(id: newId(at), text: manga.notes!, createdAt: at),
            ],
            cover: Cover(url: manga.coverUrl),
            externalRefs: [ref],
            createdAt: created,
            updatedAt: at,
          ),
        );
    }
  }
  return ImportChanges(
    newCollections: newCollections,
    newWorks: newWorks,
    updatedWorks: updated,
  );
}

List<String> _uniqueTags(List<String> tags) {
  final seen = <String>{};
  return [
    for (final t in tags)
      if (seen.add(normalize(t))) t,
  ];
}
