import 'dart:io';
import 'dart:typed_data';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:protobuf/protobuf.dart';
import 'package:shudian/data/mihon/proto/mihon_backup.pb.dart';
import 'package:shudian/data/mihon/tachibk_reader.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/history_entry.dart';
import 'package:shudian/domain/library_repository.dart';
import 'package:shudian/domain/mihon_import.dart';

BackupChapter _chapter(double number, {bool read = false, String? scanlator}) =>
    BackupChapter(
      url: '/c/$number/${scanlator ?? ''}',
      name: 'Capítulo $number',
      chapterNumber: number,
      read: read,
      scanlator: scanlator,
    );

BackupManga _manga(
  String title, {
  int source = 2499283573021220255,
  String? url,
  int chapters = 10,
  int read = 0,
  int status = 1,
  bool? favorite,
  List<int> categories = const [],
  List<String> genre = const [],
  String notes = '',
  String? cover,
}) {
  final m = BackupManga(
    source: Int64(source),
    url: url ?? '/manga/${title.toLowerCase()}',
    title: title,
    status: status,
    genre: genre,
    notes: notes,
    thumbnailUrl: cover,
    dateAdded: Int64(DateTime.utc(2025, 3, 1).millisecondsSinceEpoch),
    categories: [for (final c in categories) Int64(c)],
    chapters: [
      for (var i = 1; i <= chapters; i++)
        _chapter(i.toDouble(), read: i <= read),
    ],
  );
  if (favorite != null) m.favorite = favorite;
  return m;
}

List<int> _tachibk(
  List<BackupManga> manga, {
  List<BackupCategory>? categories,
}) => gzip.encode(
  Backup(
    backupManga: manga,
    backupCategories:
        categories ??
        [
          BackupCategory(name: 'Leyendo', order: Int64(1), id: Int64(7)),
          BackupCategory(name: 'Clásicos', order: Int64(2), id: Int64(8)),
        ],
  ).writeToBuffer(),
);

void main() {
  group('readTachibk', () {
    test('reads a gzip-compressed backup', () {
      final backup = readTachibk(_tachibk([_manga('Berserk')]));
      expect(backup.backupManga.single.title, 'Berserk');
      expect(backup.backupCategories.map((c) => c.name), [
        'Leyendo',
        'Clásicos',
      ]);
    });

    test('also reads an uncompressed message', () {
      final raw = Backup(backupManga: [_manga('Monster')]).writeToBuffer();
      expect(readTachibk(raw).backupManga.single.title, 'Monster');
    });

    test('refuses files that are not backups', () {
      expect(() => readTachibk([]), throwsA(isA<MihonFormatException>()));
      expect(
        () => readTachibk([0x1F, 0x8B, 0, 1, 2]),
        throwsA(isA<MihonFormatException>()),
      );
      expect(
        () => readTachibk(gzip.encode('hola, no soy protobuf'.codeUnits)),
        throwsA(isA<MihonFormatException>()),
      );
    });

    test('reads the wire format kotlinx.serialization writes', () {
      // Built byte by byte like Mihon does: repeated longs not packed,
      // `favorite` left out because it is true, a negative source id,
      // floats as fixed32 and a field from a newer Mihon (114).
      final chapter = CodedBufferWriter()
        ..writeField(1, PbFieldType.OS, '/c/1')
        ..writeField(2, PbFieldType.OS, 'Uno')
        ..writeField(4, PbFieldType.OB, true)
        ..writeField(9, PbFieldType.OF, 1.0);
      final manga = CodedBufferWriter()
        ..writeField(1, PbFieldType.O6, Int64(-42))
        ..writeField(2, PbFieldType.OS, '/manga/x')
        ..writeField(3, PbFieldType.OS, 'Dorohedoro')
        ..writeField(16, PbFieldType.OY, chapter.toBuffer())
        ..writeField(17, PbFieldType.O6, Int64(1))
        ..writeField(17, PbFieldType.O6, Int64(2))
        ..writeField(114, PbFieldType.OS, 'ドロヘドロ');
      final backup = CodedBufferWriter()
        ..writeField(1, PbFieldType.OY, manga.toBuffer())
        ..writeField(
          2,
          PbFieldType.OY,
          (CodedBufferWriter()
                ..writeField(1, PbFieldType.OS, 'Leyendo')
                ..writeField(2, PbFieldType.O6, Int64(1)))
              .toBuffer(),
        );
      final parsed = readTachibk(gzip.encode(backup.toBuffer()));
      final m = parsed.backupManga.single;
      expect(m.source, Int64(-42));
      expect(m.categories, [Int64(1), Int64(2)]);
      expect(m.hasFavorite(), isFalse);
      expect(m.chapters.single.read, isTrue);

      final mapped = mapMihonBackup(parsed);
      expect(mapped.manga.single.key, '-42:/manga/x');
      expect(mapped.manga.single.categories, ['Leyendo']);
      expect(mapped.manga.single.read, 1);
    });
  });

  group('mapMihonBackup', () {
    test('keeps only the library and counts what it leaves out', () {
      final mapped = mapMihonBackup(
        readTachibk(
          _tachibk([
            _manga('En biblioteca'),
            _manga('Marcado', favorite: true),
            _manga('Solo historial', favorite: false),
          ]),
        ),
      );
      expect(mapped.manga.map((m) => m.title), ['En biblioteca', 'Marcado']);
      expect(mapped.notInLibrary, 1);
    });

    test('progress counts each chapter number once', () {
      final m = _manga('Vagabond', chapters: 0)
        ..chapters.addAll([
          _chapter(1, read: true, scanlator: 'A'),
          _chapter(1, read: true, scanlator: 'B'),
          _chapter(2, read: true),
          _chapter(2.5),
          _chapter(-1),
        ]);
      final mapped = mapMihonBackup(Backup(backupManga: [m])).manga.single;
      expect(mapped.read, 2);
      expect(mapped.total, 4);
    });

    test('status comes from what was read', () {
      WorkStatus status(int read, int mihonStatus) => mapMihonBackup(
        Backup(
          backupManga: [_manga('x', read: read, status: mihonStatus)],
        ),
      ).manga.single.status;
      expect(status(0, 1), WorkStatus.planned);
      expect(status(4, 1), WorkStatus.inProgress);
      // Up to date with a series still running is still in progress.
      expect(status(10, 1), WorkStatus.inProgress);
      expect(status(10, 2), WorkStatus.completed);
      expect(status(10, 4), WorkStatus.completed);
    });

    test('categories, genres, notes, cover and date are kept', () {
      final mapped = mapMihonBackup(
        readTachibk(
          _tachibk([
            _manga(
              'Berserk',
              categories: [2, 1, 99],
              genre: ['Seinen', ' Fantasy ', ''],
              notes: '  Releer el Eclipse  ',
              cover: 'https://example.com/berserk.jpg',
            ),
          ]),
        ),
      ).manga.single;
      expect(mapped.categories, ['Clásicos', 'Leyendo']);
      expect(mapped.genres, ['Seinen', 'Fantasy']);
      expect(mapped.notes, 'Releer el Eclipse');
      expect(mapped.coverUrl, 'https://example.com/berserk.jpg');
      expect(mapped.addedAt, DateTime.utc(2025, 3, 1));
    });
  });

  group('import into the library', () {
    late Directory dir;
    late LibraryRepository repo;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('shudian_mihon_');
      repo = await LibraryRepository.open(dir);
    });

    tearDown(() async {
      await repo.close();
      await dir.delete(recursive: true);
    });

    Future<MihonImportPlan> plan(List<int> file) async =>
        planMihonImport(repo.library, mapMihonBackup(readTachibk(file)));

    Future<void> importAll(
      MihonImportPlan p, {
      Map<String, MatchChoice>? choices,
    }) => repo.applyImport(
      applyPlan(
        repo.library,
        p,
        included: {for (final i in p.items) i.manga.key},
        choices: choices ?? const {},
      ),
      message: 'Importado de Mihon',
    );

    test('first import creates works and shelves in one change', () async {
      final file = _tachibk([
        _manga(
          'Berserk',
          read: 3,
          categories: [1],
          genre: ['Seinen'],
          notes: 'Nota',
        ),
        _manga('Monster', categories: [1, 2]),
      ]);
      final p = await plan(file);
      expect(p.of(ImportAction.create), hasLength(2));
      // Nothing is saved by the preview.
      expect(repo.library.works, isEmpty);

      await importAll(p);
      final works = repo.library.works.values.toList();
      expect(works.map((w) => w.title).toSet(), {'Berserk', 'Monster'});
      expect(repo.library.collections.values.map((c) => c.name).toSet(), {
        'Leyendo',
        'Clásicos',
      });
      final berserk = works.firstWhere((w) => w.title == 'Berserk');
      expect(berserk.kind, WorkKind.manga);
      expect(berserk.progress.current, 3);
      expect(berserk.progress.total, 10);
      expect(berserk.tags, ['Seinen']);
      expect(berserk.comments.single.text, 'Nota');
      expect(berserk.externalRefs.single.provider, mihonProvider);

      final history = await repo.historyOf(berserk.id);
      expect(history.single.op, HistoryOp.create);
      expect(history.single.message, 'Importado de Mihon');
    });

    test('importing again does not duplicate nor touch my data', () async {
      await importAll(
        await plan(
          _tachibk([
            _manga('Berserk', read: 3, genre: ['Seinen']),
          ]),
        ),
      );
      final id = repo.library.works.keys.single;
      final mine = repo.work(id)!;
      await repo.updateWork(
        mine.copyWith(
          title: 'Berserk (mi edición)',
          rating: 10,
          status: WorkStatus.paused,
          tags: ['favorito'],
        ),
      );
      await repo.addComment(id, 'Mi comentario');

      // Same backup: nothing to do.
      final again = await plan(
        _tachibk([
          _manga('Berserk', read: 3, genre: ['Seinen']),
        ]),
      );
      expect(again.of(ImportAction.unchanged), hasLength(1));

      // Later backup with more chapters read and a cover.
      final later = await plan(
        _tachibk([
          _manga(
            'Berserk',
            chapters: 12,
            read: 8,
            genre: ['Seinen', 'Acción'],
            notes: 'Otra nota',
            cover: 'https://example.com/b.jpg',
          ),
        ]),
      );
      final update = later.of(ImportAction.update).single;
      expect(update.changes, [
        'Leídos: 3 → 8 capítulos',
        'Total: 10 → 12 capítulos',
        'Portada añadida',
      ]);
      await importAll(later);

      expect(repo.library.works, hasLength(1));
      final now = repo.work(id)!;
      expect(now.progress.current, 8);
      expect(now.progress.total, 12);
      expect(now.cover.url, 'https://example.com/b.jpg');
      expect(now.title, 'Berserk (mi edición)');
      expect(now.rating, 10);
      expect(now.status, WorkStatus.paused);
      expect(now.tags, ['favorito']);
      expect(now.comments.single.text, 'Mi comentario');
    });

    test('less read in Mihon never lowers my progress', () async {
      await importAll(await plan(_tachibk([_manga('Monster', read: 9)])));
      final again = await plan(_tachibk([_manga('Monster', read: 2)]));
      expect(again.of(ImportAction.unchanged), hasLength(1));
    });

    test(
      'a work with the same title is a possible match I decide on',
      () async {
        final manual = await repo.createWork(
          kind: WorkKind.manga,
          title: 'Pluto',
        );
        final p = await plan(_tachibk([_manga('PLUTO', read: 4)]));
        final match = p.of(ImportAction.possibleMatch).single;
        expect(match.existing!.id, manual.id);

        await importAll(p, choices: {match.manga.key: MatchChoice.skip});
        expect(repo.library.works, hasLength(1));
        expect(repo.work(manual.id)!.progress.current, 0);

        await importAll(p, choices: {match.manga.key: MatchChoice.link});
        expect(repo.library.works, hasLength(1));
        expect(repo.work(manual.id)!.progress.current, 4);
        // Once linked, it is recognised by its origin.
        final again = await plan(_tachibk([_manga('PLUTO', read: 4)]));
        expect(again.of(ImportAction.unchanged), hasLength(1));
      },
    );

    test('creating a new one from a possible match', () async {
      await repo.createWork(kind: WorkKind.manga, title: 'Pluto');
      final p = await plan(_tachibk([_manga('Pluto')]));
      await importAll(
        p,
        choices: {p.items.single.manga.key: MatchChoice.createNew},
      );
      expect(repo.library.works, hasLength(2));
    });

    test('shelves with the same name are reused', () async {
      final mine = await repo.createCollection('leyendo');
      await importAll(
        await plan(
          _tachibk([
            _manga('Akira', categories: [1]),
          ]),
        ),
      );
      expect(repo.library.collections, hasLength(1));
      expect(repo.library.works.values.single.collectionIds, [mine.id]);
    });

    test('unticked items are not imported', () async {
      final p = await plan(_tachibk([_manga('Akira'), _manga('Pluto')]));
      await repo.applyImport(
        applyPlan(repo.library, p, included: {p.items.first.manga.key}),
        message: 'Importado de Mihon',
      );
      expect(repo.library.works.values.map((w) => w.title), ['Akira']);
    });
  });

  test('a large backup maps quickly', () {
    final backup = Backup(
      backupManga: [
        for (var i = 0; i < 3000; i++)
          _manga('Obra $i', chapters: 50, read: 20),
      ],
    );
    final bytes = Uint8List.fromList(gzip.encode(backup.writeToBuffer()));
    final watch = Stopwatch()..start();
    final mapped = mapMihonBackup(readTachibk(bytes));
    expect(mapped.manga, hasLength(3000));
    expect(watch.elapsedMilliseconds, lessThan(3000));
  });
}
