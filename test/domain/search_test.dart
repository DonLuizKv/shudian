import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/model/collection.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/library.dart';
import 'package:shudian/data/model/work.dart';
import 'package:shudian/domain/search.dart';

final _date = DateTime.utc(2026);

Work _w(
  String id,
  String title, {
  WorkKind kind = WorkKind.anime,
  WorkStatus status = WorkStatus.planned,
  List<String> alt = const [],
  List<String> tags = const [],
  List<String> collections = const [],
  double? rating,
  String? comment,
  int day = 1,
}) => Work(
  id: id,
  kind: kind,
  title: title,
  altTitles: alt,
  status: status,
  tags: tags,
  collectionIds: collections,
  rating: rating,
  comments: [
    if (comment != null) Comment(id: 'c$id', text: comment, createdAt: _date),
  ],
  createdAt: DateTime.utc(2026, 1, day),
  updatedAt: DateTime.utc(2026, 2, day),
);

final _library = Library(
  works: {
    for (final w in [
      _w('1', 'Pokémon', tags: ['Aventura'], rating: 6),
      _w(
        '2',
        'Shingeki no Kyojin',
        alt: ['Attack on Titan'],
        tags: ['acción'],
        rating: 9,
        kind: WorkKind.manga,
        collections: ['c'],
        day: 5,
      ),
      _w(
        '3',
        'Kyojin no Hoshi',
        status: WorkStatus.completed,
        rating: 7.5,
        day: 3,
      ),
      _w(
        '4',
        'Aria',
        tags: ['Iyashikei', 'aventura'],
        comment: 'Ideal para dormir',
        status: WorkStatus.completed,
        collections: ['gone'],
        day: 2,
      ),
    ])
      w.id: w,
  },
  collections: {
    'c': Collection(id: 'c', name: 'Favoritos', order: 0, createdAt: _date),
  },
);

List<String> _ids(WorkFilter f) => [
  for (final w in searchWorks(_library, f)) w.id,
];

void main() {
  test('normalize ignores case, accents and extra spaces', () {
    expect(normalize('  Pokémon   Ñandú '), 'pokemon nandu');
  });

  test('finds by title without accents, alt titles, tags and comments', () {
    expect(_ids(const WorkFilter(query: 'pokemon')), ['1']);
    expect(_ids(const WorkFilter(query: 'titan')), ['2']);
    expect(_ids(const WorkFilter(query: 'iyashi')), ['4']);
    expect(_ids(const WorkFilter(query: 'dormir')), ['4']);
    expect(_ids(const WorkFilter(query: 'nada de esto')), isEmpty);
  });

  test('every word must match and title starts rank first', () {
    expect(_ids(const WorkFilter(query: 'kyojin')), ['3', '2']);
    expect(_ids(const WorkFilter(query: 'kyojin shingeki')), ['2']);
  });

  test('filters combine', () {
    expect(_ids(const WorkFilter(kinds: {WorkKind.manga})), ['2']);
    expect(_ids(const WorkFilter(statuses: {WorkStatus.completed})), [
      '4',
      '3',
    ]);
    expect(_ids(const WorkFilter(tags: {'AVENTURA'})), ['4', '1']);
    expect(_ids(const WorkFilter(tags: {'aventura', 'iyashikei'})), ['4']);
    expect(_ids(const WorkFilter(minRating: 7.5)), ['3', '2']);
    expect(_ids(const WorkFilter(collectionId: 'c')), ['2']);
    // A work in a deleted collection counts as "Sin estante".
    expect(_ids(const WorkFilter(collectionId: noCollection)), ['4', '3', '1']);
    expect(
      _ids(const WorkFilter(query: 'a', statuses: {WorkStatus.completed})),
      ['4'],
    );
  });

  test('sorting', () {
    expect(_ids(const WorkFilter(sort: WorkSort.rating)), ['2', '3', '1', '4']);
    expect(_ids(const WorkFilter(sort: WorkSort.added)), ['2', '3', '4', '1']);
    expect(_ids(const WorkFilter(sort: WorkSort.updated)), [
      '2',
      '3',
      '4',
      '1',
    ]);
    expect(_ids(const WorkFilter()), ['4', '3', '1', '2']);
  });

  test('isActive and filterCount', () {
    expect(const WorkFilter(sort: WorkSort.rating).isActive, isFalse);
    const f = WorkFilter(query: 'x', kinds: {WorkKind.anime}, minRating: 5);
    expect(f.isActive, isTrue);
    expect(f.filterCount, 2);
    expect(f.clearFilters().filterCount, 0);
    expect(f.clearFilters().query, 'x');
  });

  test('tags are counted ignoring case', () {
    expect(allTags(_library).first, ('Aventura', 2));
  });

  test('searching thousands of works is fast', () {
    final big = Library(
      works: {
        for (var i = 0; i < 5000; i++)
          '$i': _w('$i', 'Obra número $i', tags: ['etiqueta ${i % 50}']),
      },
    );
    searchWorks(big, const WorkFilter(query: 'obra'));
    final watch = Stopwatch()..start();
    final found = searchWorks(big, const WorkFilter(query: 'numero 42'));
    watch.stop();
    expect(found.first.title, 'Obra número 42');
    expect(watch.elapsedMilliseconds, lessThan(150));
  });
}
