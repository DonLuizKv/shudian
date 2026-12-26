import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/history_entry.dart';
import 'package:shudian/data/model/work.dart';
import 'package:shudian/domain/history_text.dart';
import 'package:shudian/domain/library_repository.dart';

void main() {
  late Directory dir;
  late LibraryRepository repo;
  var now = DateTime.utc(2026, 12, 28, 10);
  DateTime clock() => now = now.add(const Duration(minutes: 1));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shudian_history_');
    repo = await LibraryRepository.open(dir, clock: clock);
  });

  tearDown(() async {
    await repo.close();
    await dir.delete(recursive: true);
  });

  test('changes read as sentences', () async {
    final shelf = await repo.createCollection('Favoritos');
    final work = await repo.createWork(kind: WorkKind.manga, title: 'Monster');
    await repo.updateWork(
      work.copyWith(
        status: WorkStatus.inProgress,
        rating: 8.5,
        collectionIds: [shelf.id],
        progress: work.progress.copyWith(current: 12, total: 162),
      ),
      message: 'Empiezo',
    );
    await repo.addComment(work.id, 'Johan da miedo.');
    await repo.startReread(work.id);

    final history = await repo.historyOf(work.id);
    final texts = [
      for (final e in history) describeEntry(e, repo.library).toString(),
    ];
    expect(
      texts,
      containsAll([
        'Añadida a la librería',
        'Estado: Pendiente → En curso',
        'Nota: sin nota → 8,5',
        'Estantes: añadido: Favoritos',
        'Progreso: 0 capítulos → 12 / 162 capítulos',
        'Comentario nuevo: «Johan da miedo.»',
        'Relectura empezada',
      ]),
    );
  });

  test('one save is one group with its message; notes replace it', () async {
    final work = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    final changes = await repo.updateWork(
      work.copyWith(status: WorkStatus.completed, rating: 9),
      message: 'Precioso',
    );
    var history = await repo.historyOf(work.id);
    var groups = groupHistory(history);
    expect(groups, hasLength(2));
    expect(groups.first, hasLength(2));
    expect(groupMessage(groups.first, history), 'Precioso');

    await repo.addNote(changes.first.seq, 'Lo mejor del año');
    history = await repo.historyOf(work.id);
    groups = groupHistory(history);
    // The note does not make a group of its own.
    expect(groups, hasLength(2));
    expect(groupMessage(groups.first, history), 'Lo mejor del año');
    expect(groupMessage(groups.last, history), isNull);
  });

  test('deleted works are listed and come back as they were', () async {
    final kept = await repo.createWork(kind: WorkKind.anime, title: 'Aria');
    final gone = await repo.createWork(
      kind: WorkKind.anime,
      title: 'Planetes',
      rating: 9,
      tags: ['espacio'],
    );
    await repo.deleteWork(gone.id);
    final deleted = await repo.deletedWorks();
    expect(deleted.single.work, gone.id);

    await repo.restore(deleted.single.seq);
    final back = repo.work(gone.id)!;
    expect(back.rating, 9);
    expect(back.tags, ['espacio']);
    expect(await repo.deletedWorks(), isEmpty);
    expect(repo.work(kept.id), isNotNull);
    expect(
      describeEntry((await repo.historyOf(gone.id)).last, repo.library).title,
      'Recuperada en la librería',
    );
  });

  test('restoring a removed tag and an edited comment', () async {
    final work = await repo.createWork(
      kind: WorkKind.anime,
      title: 'Aria',
      tags: ['calma'],
    );
    final [removed] = await repo.updateWork(work.copyWith(tags: []));
    final comment = await repo.addComment(work.id, 'Primera');
    await repo.editComment(work.id, comment.id, 'Segunda');
    final history = await repo.historyOf(work.id);
    final edit = history.lastWhere((e) => e.op == HistoryOp.update);

    await repo.restore(removed.seq);
    await repo.restore(edit.seq);
    final now = repo.work(work.id)!;
    expect(now.tags, ['calma']);
    expect(now.comments.single.text, 'Primera');
  });

  test('values are written in words', () {
    final library = repo.library;
    expect(formatValue('rating', null, library), 'sin nota');
    expect(
      formatValue('status', 'seenForgotten', library),
      'Visto, no lo recuerdo',
    );
    expect(formatValue('collectionIds', 'x', library), 'estante eliminado');
    expect(
      formatValue(
        'progress',
        const Progress(current: 3, unit: ProgressUnit.volume).toJson(),
        library,
      ),
      '3 tomos',
    );
  });
}
