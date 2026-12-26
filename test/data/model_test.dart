import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/changes.dart';
import 'package:shudian/data/ids.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/history_entry.dart';
import 'package:shudian/data/model/json.dart';
import 'package:shudian/data/model/library.dart';
import 'package:shudian/data/model/work.dart';

final _date = DateTime.utc(2026, 12, 28, 10);

Work _full() => Work(
  id: 'w1',
  kind: WorkKind.manga,
  title: 'Berserk',
  altTitles: ['ベルセルク'],
  status: WorkStatus.inProgress,
  progress: const Progress(
    current: 120,
    total: 374,
    unit: ProgressUnit.chapter,
  ),
  rating: 9.5,
  tags: ['seinen', 'fantasía oscura'],
  collectionIds: ['c1'],
  comments: [Comment(id: 'k1', text: 'Eclipse.', createdAt: _date)],
  cover: const Cover(url: 'https://example.com/b.jpg', thumb: 'abc'),
  relations: const [Relation(workId: 'w2', type: RelationType.adaptation)],
  rereads: [Reread(id: 'r1', startedAt: _date)],
  externalRefs: const [ExternalRef(provider: 'mihon', key: '123:/manga/1')],
  extra: const {'magazine': 'Young Animal'},
  createdAt: _date,
  updatedAt: _date,
);

void main() {
  test('a work survives a JSON round trip', () {
    final json = _full().toJson();
    expect(jsonEquals(Work.fromJson(json).toJson(), json), isTrue);
  });

  test('empty fields are left out of the JSON', () {
    final json = Work(
      id: 'w1',
      kind: WorkKind.anime,
      title: 'Mushishi',
      createdAt: _date,
      updatedAt: _date,
    ).toJson();
    expect(json.keys.toSet(), {
      'id',
      'kind',
      'title',
      'status',
      'progress',
      'createdAt',
      'updatedAt',
    });
    expect(json['progress'], {'unit': 'episode'});
  });

  test('the rating goes from 0.5 to 10 in half points', () {
    Work rated(double r) => _full().copyWith(rating: r);
    expect(rated(0.5).rating, 0.5);
    expect(rated(7.5).rating, 7.5);
    expect(rated(10).rating, 10);
    expect(_full().copyWith(rating: null).rating, isNull);
    expect(() => rated(0), throwsArgumentError);
    expect(() => rated(7.3), throwsArgumentError);
    expect(() => rated(10.5), throwsArgumentError);
  });

  test('every status of the design exists', () {
    expect(WorkStatus.values.map((s) => s.label), [
      'Pendiente',
      'En curso',
      'Terminado',
      'Pausado',
      'Abandonado',
      'Visto, no lo recuerdo',
    ]);
  });

  test('ids are 26 characters and sort by time', () {
    final a = newId(DateTime.utc(2026));
    final b = newId(DateTime.utc(2027));
    expect(a, hasLength(26));
    expect(a.compareTo(b), lessThan(0));
    expect(newId(), isNot(newId()));
  });

  group('diffWork and applyEntry', () {
    Library withWork(Work w) => Library(seq: 0, works: {w.id: w});

    Work replay(Work before, Work after) {
      var library = withWork(before);
      for (final (i, entry) in diffWork(before, after).indexed) {
        library = applyEntry(library, entry.copyWith(seq: i + 1, at: _date));
      }
      return library.works[before.id]!;
    }

    test('only the changed fields are recorded', () {
      final before = _full();
      final after = before.copyWith(
        status: WorkStatus.completed,
        progress: before.progress.copyWith(current: 374),
      );
      final entries = diffWork(before, after);
      expect(entries.map((e) => (e.op, e.field)).toSet(), {
        (HistoryOp.set, 'status'),
        (HistoryOp.set, 'progress'),
      });
      final status = entries.firstWhere((e) => e.field == 'status');
      expect(status.oldValue, 'inProgress');
      expect(status.newValue, 'completed');
    });

    test('list changes are recorded item by item', () {
      final before = _full();
      final after = before.copyWith(
        tags: ['seinen', 'clásico'],
        comments: [
          Comment(
            id: 'k1',
            text: 'El Eclipse.',
            createdAt: _date,
            editedAt: _date,
          ),
          Comment(id: 'k2', text: 'Releer.', createdAt: _date),
        ],
      );
      final entries = diffWork(before, after);
      expect(entries.map((e) => (e.op, e.field, e.key)).toSet(), {
        (HistoryOp.remove, 'tags', null),
        (HistoryOp.add, 'tags', null),
        (HistoryOp.update, 'comments', 'k1'),
        (HistoryOp.add, 'comments', null),
      });
      expect(
        entries.firstWhere((e) => e.op == HistoryOp.remove).oldValue,
        'fantasía oscura',
      );
    });

    test('applying the diff gives the edited work', () {
      final before = _full();
      final after = before.copyWith(
        title: 'Berserk (Deluxe)',
        rating: null,
        tags: [],
        cover: const Cover(url: 'https://example.com/c.jpg'),
        comments: [],
        relations: const [Relation(workId: 'w3', type: RelationType.sequel)],
        extra: const {'magazine': 'Young Animal', 'volumes': 42},
      );
      final result = replay(before, after);
      final expected = after.toJson()..remove('updatedAt');
      final actual = result.toJson()..remove('updatedAt');
      expect(jsonEquals(actual, expected), isTrue, reason: '$actual');
    });

    test('entries out of order are refused', () {
      final entry = diffWork(
        _full(),
        _full().copyWith(title: 'X'),
      ).single.copyWith(seq: 5, at: _date);
      expect(() => applyEntry(withWork(_full()), entry), throwsStateError);
    });
  });
}
