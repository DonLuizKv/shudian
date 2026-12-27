import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/backup/shudian_export.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/history_entry.dart';
import 'package:shudian/data/model/settings.dart';
import 'package:shudian/domain/library_repository.dart';
import 'package:shudian/domain/shudian_merge.dart';

void main() {
  late Directory root;
  var now = DateTime.utc(2026, 12, 28, 10);
  DateTime clock() => now = now.add(const Duration(minutes: 1));

  setUp(() async {
    root = await Directory.systemTemp.createTemp('shudian_export_');
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  Future<LibraryRepository> openRepo(String name) =>
      LibraryRepository.open(Directory('${root.path}/$name'), clock: clock);

  /// A phone with some data, exported, then a second phone.
  Future<(LibraryRepository, ShudianExport)> exported(
    Future<void> Function(LibraryRepository) fill,
  ) async {
    final a = await openRepo('a');
    await fill(a);
    final export = await a.exportData();
    return (a, export);
  }

  test('the export round-trips through its file format', () async {
    final (a, export) = await exported((a) async {
      final shelf = await a.createCollection('Favoritos');
      final w = await a.createWork(
        kind: WorkKind.anime,
        title: 'Frieren',
        collectionIds: [shelf.id],
      );
      await a.addComment(w.id, 'Preciosa');
    });
    final bytes = encodeExport(
      ShudianExport(
        library: export.library,
        history: export.history,
        exportedAt: export.exportedAt,
        settings: const Settings(theme: 'navy'),
      ),
    );
    final back = decodeExport(bytes);
    expect(back.library.works.values.single.title, 'Frieren');
    expect(back.history.length, export.history.length);
    expect(back.settings!.theme, 'navy');
    await a.close();
  });

  test('other files are refused', () {
    expect(
      () => decodeExport(gzip.encode('{"format":"otra"}'.codeUnits)),
      throwsA(isA<ExportFormatException>()),
    );
    expect(
      () => decodeExport([1, 2, 3]),
      throwsA(isA<ExportFormatException>()),
    );
  });

  test(
    'an empty library takes the export as it was, history included',
    () async {
      final (a, export) = await exported((a) async {
        final w = await a.createWork(kind: WorkKind.manga, title: 'Monster');
        await a.updateWork(
          w.copyWith(status: WorkStatus.completed),
          message: 'Fin',
        );
      });
      final b = await openRepo('b');
      expect(b.isEmpty, isTrue);
      await b.restoreAll(export);
      final id = export.library.works.keys.single;
      expect(b.work(id)!.status, WorkStatus.completed);
      final history = await b.historyOf(id);
      expect(history.map((e) => e.message), [null, 'Fin']);
      await b.close();

      // Reopening does not replay anything twice.
      final again = await openRepo('b');
      expect(again.library.seq, export.library.seq);
      expect(again.work(id)!.status, WorkStatus.completed);
      await again.close();
      await a.close();
    },
  );

  group('merging into a library with data', () {
    test('new works and shelves are added; equal ones are left', () async {
      final (a, export) = await exported((a) async {
        await a.createCollection('Favoritos');
        await a.createWork(kind: WorkKind.anime, title: 'Aria');
      });
      final b = await openRepo('b');
      await b.restoreAll(export);
      await a.createWork(kind: WorkKind.anime, title: 'Mushishi');
      await a.createCollection('Pendientes');
      final later = await a.exportData();

      final plan = planMerge(b.library, await _history(b), later);
      expect(plan.newWorks.map((w) => w.title), ['Mushishi']);
      expect(plan.newCollections.map((c) => c.name), ['Pendientes']);
      expect(plan.unchanged, 1);
      expect(plan.hasQuestions, isFalse);

      await b.applyImport(resolveMerge(plan), message: 'Importado');
      expect(b.library.works, hasLength(2));
      expect(b.library.collections, hasLength(2));
      await a.close();
      await b.close();
    });

    test('a change on one side only is taken without asking', () async {
      final (a, start) = await exported((a) async {
        await a.createWork(kind: WorkKind.anime, title: 'Aria', rating: 6);
        await a.createWork(kind: WorkKind.anime, title: 'Planetes');
      });
      final b = await openRepo('b');
      await b.restoreAll(start);
      final aria = start.library.works.values.firstWhere(
        (w) => w.title == 'Aria',
      );
      final planetes = start.library.works.values.firstWhere(
        (w) => w.title == 'Planetes',
      );

      // In the file Aria got a better rating; here Planetes was finished.
      await a.updateWork(a.work(aria.id)!.copyWith(rating: 9));
      await b.updateWork(
        b.work(planetes.id)!.copyWith(status: WorkStatus.completed),
      );
      final later = await a.exportData();

      final plan = planMerge(b.library, await _history(b), later);
      expect(plan.conflicts, isEmpty);
      await b.applyImport(resolveMerge(plan), message: 'Importado');
      expect(b.work(aria.id)!.rating, 9);
      expect(b.work(planetes.id)!.status, WorkStatus.completed);
      await a.close();
      await b.close();
    });

    test('a field changed on both sides is a conflict I settle', () async {
      final (a, start) = await exported((a) async {
        await a.createWork(
          kind: WorkKind.anime,
          title: 'Aria',
          status: WorkStatus.inProgress,
          tags: ['calma'],
        );
      });
      final b = await openRepo('b');
      await b.restoreAll(start);
      final id = start.library.works.keys.single;
      await a.updateWork(
        a
            .work(id)!
            .copyWith(status: WorkStatus.completed, tags: ['calma', 'mar']),
      );
      await b.updateWork(
        b
            .work(id)!
            .copyWith(status: WorkStatus.dropped, tags: ['calma', 'noche']),
      );
      final later = await a.exportData();

      final plan = planMerge(b.library, await _history(b), later);
      final conflict = plan.conflicts.single;
      expect(conflict.fields.map((f) => f.field), ['status']);
      // Tags added on each side are both kept, without asking.
      expect(conflict.merged.tags.toSet(), {'calma', 'noche', 'mar'});

      // Without a choice, mine stays.
      expect(resolveMerge(plan).updatedWorks.single.status, WorkStatus.dropped);
      await b.applyImport(
        resolveMerge(plan, workChoices: {'$id/status': ConflictChoice.theirs}),
        message: 'Importado',
      );
      expect(b.work(id)!.status, WorkStatus.completed);
      await a.close();
      await b.close();
    });

    test('items removed on one side stay removed', () async {
      final (a, start) = await exported((a) async {
        await a.createWork(
          kind: WorkKind.anime,
          title: 'Aria',
          tags: ['calma', 'mar'],
        );
      });
      final b = await openRepo('b');
      await b.restoreAll(start);
      final id = start.library.works.keys.single;
      await b.updateWork(b.work(id)!.copyWith(tags: ['calma']));
      final later = await a.exportData();

      final plan = planMerge(b.library, await _history(b), later);
      expect(plan.unchanged, 1);
      await a.close();
      await b.close();
    });

    test('comments from both sides are kept', () async {
      final (a, start) = await exported((a) async {
        await a.createWork(kind: WorkKind.anime, title: 'Aria');
      });
      final b = await openRepo('b');
      await b.restoreAll(start);
      final id = start.library.works.keys.single;
      await a.addComment(id, 'Desde el otro teléfono');
      await b.addComment(id, 'Desde este');
      final later = await a.exportData();

      final plan = planMerge(b.library, await _history(b), later);
      await b.applyImport(resolveMerge(plan), message: 'Importado');
      expect(b.work(id)!.comments.map((c) => c.text).toSet(), {
        'Desde el otro teléfono',
        'Desde este',
      });
      await a.close();
      await b.close();
    });

    test('a work I deleted here is asked about, not brought back', () async {
      final (a, start) = await exported((a) async {
        await a.createWork(kind: WorkKind.anime, title: 'Aria');
        await a.createWork(kind: WorkKind.anime, title: 'Mushishi');
      });
      final b = await openRepo('b');
      await b.restoreAll(start);
      final aria = start.library.works.values.firstWhere(
        (w) => w.title == 'Aria',
      );
      await b.deleteWork(aria.id);

      final plan = planMerge(b.library, await _history(b), start);
      expect(plan.deletedHere.single.id, aria.id);
      expect(plan.newWorks, isEmpty);

      await b.applyImport(resolveMerge(plan), message: 'Importado');
      expect(b.work(aria.id), isNull);
      await b.applyImport(
        resolveMerge(plan, restore: {aria.id}),
        message: 'Importado',
      );
      expect(b.work(aria.id)!.title, 'Aria');
      await a.close();
      await b.close();
    });

    test('shelves renamed differently on each side are asked about', () async {
      final (a, start) = await exported((a) async {
        await a.createCollection('Favs');
      });
      final b = await openRepo('b');
      await b.restoreAll(start);
      final id = start.library.collections.keys.single;
      await a.renameCollection(id, 'Favoritos');
      await b.renameCollection(id, 'Mejores');
      final later = await a.exportData();

      final plan = planMerge(b.library, await _history(b), later);
      expect(plan.collectionConflicts.single.theirs.name, 'Favoritos');
      await b.applyImport(
        resolveMerge(plan, collectionChoices: {id: ConflictChoice.theirs}),
        message: 'Importado',
      );
      expect(b.library.collections[id]!.name, 'Favoritos');
      await a.close();
      await b.close();
    });
  });
}

/// My whole history, as the merge reads it.
Future<List<HistoryEntry>> _history(LibraryRepository repo) async =>
    (await repo.exportData()).history;
