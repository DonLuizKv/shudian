import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shudian/core/theme/shudian_themes.dart';
import 'package:shudian/core/theme/spines.dart';
import 'package:shudian/data/model/collection.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/library.dart';
import 'package:shudian/data/model/work.dart';
import 'package:shudian/domain/shelves.dart';

final _date = DateTime.utc(2026);

Work _w(
  String id, {
  String? title,
  List<String> collections = const [],
  List<String> tags = const [],
  List<Relation> relations = const [],
  WorkStatus status = WorkStatus.planned,
  int? total,
  DateTime? updated,
}) => Work(
  id: id,
  kind: WorkKind.anime,
  title: title ?? id,
  collectionIds: collections,
  tags: tags,
  relations: relations,
  status: status,
  progress: Progress(total: total, unit: ProgressUnit.episode),
  createdAt: _date,
  updatedAt: updated ?? _date,
);

Library _lib(List<Work> works, [List<Collection> collections = const []]) =>
    Library(
      works: {for (final w in works) w.id: w},
      collections: {for (final c in collections) c.id: c},
    );

void main() {
  group('spines', () {
    final palette = paletteOf(ShudianThemeId.neonPink);

    test('the same work always gets the same spine', () {
      final a = spineFor(_w('01JABC'), palette);
      final b = spineFor(_w('01JABC'), palette);
      expect(a.color, b.color);
      expect(a.heightFactor, b.heightFactor);
      expect(a.thickness, b.thickness);
    });

    test('longer works have thicker spines, within limits', () {
      double thick(int? total) =>
          spineFor(_w('x', total: total), palette).thickness;
      expect(thick(1), minSpineThickness);
      expect(thick(12), lessThan(thick(100)));
      expect(thick(100), lessThan(thick(1000)));
      expect(thick(5000), maxSpineThickness);
      expect(
        thick(null),
        inInclusiveRange(minSpineThickness, maxSpineThickness),
      );
    });

    test('chapters count less than episodes for the thickness', () {
      const episodes = Progress(total: 100, unit: ProgressUnit.episode);
      const chapters = Progress(total: 100, unit: ProgressUnit.chapter);
      expect(spineThickness(chapters), lessThan(spineThickness(episodes)));
    });

    test('colours come from the palette and about one in ten is accent', () {
      for (final id in ShudianThemeId.values) {
        final p = paletteOf(id);
        final allowed = spineColors(p).toSet();
        var accent = 0;
        for (var i = 0; i < 2000; i++) {
          final style = spineFor(_w('work-$i'), p);
          expect(allowed, contains(style.color));
          expect(style.heightFactor, inInclusiveRange(0.78, 1.0));
          if (style.color == spineColors(p).last) accent++;
        }
        expect(accent / 2000, closeTo(0.1, 0.04));
      }
    });

    test('spine text contrasts with its colour', () {
      for (final id in ShudianThemeId.values) {
        final p = paletteOf(id);
        for (var i = 0; i < 200; i++) {
          final s = spineFor(_w('w$i'), p);
          expect(
            contrastRatio(s.color, s.textColor),
            greaterThan(4.5),
            reason: '$id ${s.color}',
          );
        }
      }
    });

    test('in Papel no spine text uses the green', () {
      final p = paletteOf(ShudianThemeId.paper);
      for (var i = 0; i < 200; i++) {
        expect(spineFor(_w('w$i'), p).textColor, isNot(p.accent));
      }
    });

    test('the book page swaps the colours and the accent is only a fill', () {
      final p = paletteOf(ShudianThemeId.neonPink).forPage();
      expect(p.background, const Color(0xFFF2EFEA));
      expect(p.ink, const Color(0xFF020106));
      expect(p.accentInk, p.ink);
      expect(p.onAccent, const Color(0xFF020106));
    });
  });

  group('buildShelves', () {
    final shelfA = Collection(id: 'a', name: 'A', order: 1, createdAt: _date);
    final shelfB = Collection(id: 'b', name: 'B', order: 0, createdAt: _date);

    test('my collections in order, then the works without one', () {
      final shelves = buildShelves(
        _lib(
          [
            _w('1', title: 'zeta', collections: ['a']),
            _w('2', title: 'alfa', collections: ['a', 'b']),
            _w('3'),
            _w('4', collections: ['gone']),
          ],
          [shelfA, shelfB],
        ),
      );
      expect(shelves.map((s) => s.name), ['B', 'A', 'Sin estante']);
      expect(shelves[1].works.map((w) => w.title), ['alfa', 'zeta']);
      expect(shelves[0].works.map((w) => w.id), ['2']);
      // A work whose collection no longer exists has no shelf.
      expect(shelves[2].works.map((w) => w.id), ['3', '4']);
    });

    test('no "Sin estante" when every work has a shelf', () {
      final shelves = buildShelves(
        _lib(
          [
            _w('1', collections: ['a']),
          ],
          [shelfA],
        ),
      );
      expect(shelves.map((s) => s.name), ['A']);
    });

    test('empty collections are kept', () {
      expect(buildShelves(_lib([], [shelfA])).single.works, isEmpty);
    });
  });

  test('the lectern shows what is in progress, latest first', () {
    final works = lecternWorks(
      _lib([
        _w('1', status: WorkStatus.inProgress, updated: DateTime.utc(2026, 1)),
        _w('2', status: WorkStatus.completed),
        _w('3', status: WorkStatus.inProgress, updated: DateTime.utc(2026, 3)),
      ]),
    );
    expect(works.map((w) => w.id), ['3', '1']);
  });

  group('relatedWorks', () {
    test('explicit relations from both sides, then shared tags', () {
      final library = _lib([
        _w(
          'main',
          tags: ['mecha', 'Drama'],
          relations: const [
            Relation(workId: 'movie', type: RelationType.adaptation),
          ],
        ),
        _w('movie'),
        _w(
          's2',
          relations: const [
            Relation(workId: 'main', type: RelationType.sequel),
          ],
        ),
        _w('both', tags: ['drama', 'mecha']),
        _w('one', tags: ['mecha']),
        _w('none', tags: ['comedia']),
      ]);
      final related = relatedWorks(library, library.works['main']!);
      expect(related.map((r) => r.work.id), ['movie', 's2', 'both', 'one']);
      expect(related[0].relation, RelationType.adaptation);
      // "s2 is a sequel of main" seen from main: main is its prequel.
      expect(related[1].relation, RelationType.prequel);
      expect(related[2].sharedTags, hasLength(2));
    });
  });
}
