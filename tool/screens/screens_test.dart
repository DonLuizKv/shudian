// Renders the main screens with sample data in every theme, with the real
// fonts, into tool/.cache/screens/. A quick visual check without a phone:
//
//     flutter test tool/screens/screens_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/app.dart';
import 'package:shudian/core/providers.dart';
import 'package:shudian/core/theme/shudian_themes.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/settings.dart';
import 'package:shudian/data/model/work.dart';
import 'package:shudian/domain/library_repository.dart';

Future<void> _loadFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> _seed(LibraryRepository repo) async {
  final favs = await repo.createCollection('Favoritos');
  final classics = await repo.createCollection('Clásicos');
  const titles = [
    ('Frieren', WorkKind.anime, 28, WorkStatus.completed),
    ('Mushishi', WorkKind.anime, 46, WorkStatus.completed),
    ('Berserk', WorkKind.manga, 374, WorkStatus.inProgress),
    ('Vagabond', WorkKind.manga, 327, WorkStatus.paused),
    ('Yotsuba&!', WorkKind.manga, 117, WorkStatus.inProgress),
    ('Cowboy Bebop', WorkKind.anime, 26, WorkStatus.completed),
    ('One Piece', WorkKind.anime, 1120, WorkStatus.inProgress),
    ('Aria', WorkKind.anime, 13, WorkStatus.seenForgotten),
    ('Monster', WorkKind.manga, 162, WorkStatus.completed),
    ('Planetes', WorkKind.anime, 26, WorkStatus.planned),
    ('Akira', WorkKind.manga, 120, WorkStatus.completed),
    ('Haibane Renmei', WorkKind.anime, 13, WorkStatus.dropped),
  ];
  for (final (i, (title, kind, total, status)) in titles.indexed) {
    await repo.createWork(
      kind: kind,
      title: title,
      status: status,
      rating: i.isEven ? 8.5 : null,
      tags: i % 3 == 0 ? ['clásico', 'drama'] : ['aventura'],
      collectionIds: [if (i < 5) favs.id, if (i % 3 == 0) classics.id],
      progress: Progress(
        current: status == WorkStatus.completed ? total : total ~/ 3,
        total: total,
        unit: kind.defaultUnit,
      ),
    );
  }
}

void main() {
  final out = Directory('tool/.cache/screens');

  for (final theme in ShudianThemeId.values) {
    testWidgets('screens in ${theme.name}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      final dir = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('shudian_screens_'),
      ))!;
      final repo = (await tester.runAsync(() async {
        await _loadFonts();
        final repo = await LibraryRepository.open(dir);
        await _seed(repo);
        return repo;
      }))!;
      addTearDown(
        () => tester.runAsync(() async {
          await repo.close();
          // Settings written under the fake clock may still hold a file;
          // the system cleans its temporary folder anyway.
          try {
            await dir.delete(recursive: true);
          } on FileSystemException {
            // Left for the system.
          }
        }),
      );

      final boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            retry: (_, _) => null,
            overrides: [
              dataDirProvider.overrideWithValue(dir),
              repositoryProvider.overrideWith((ref) => repo),
              initialSettingsProvider.overrideWithValue(
                Settings(theme: theme.name, animations: false),
              ),
            ],
            child: const ShudianApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> shot(String name) async {
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 1);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          await out.create(recursive: true);
          await File('${out.path}/${theme.name}_$name.png')
              .writeAsBytes(png!.buffer.asUint8List());
        });
      }

      await shot('home');
      await tester.tap(find.bySemanticsLabel(RegExp('^Berserk')).first);
      await tester.pumpAndSettle();
      await shot('book');

      // Back home, a search with results as a list, then the grid view.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pumpAndSettle();
      await shot('search');
      await tester.enterText(find.byType(TextField), '');
      await tester.tap(find.byTooltip('Vista'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cuadrícula'));
      await tester.pumpAndSettle();
      await shot('grid');
    });
  }
}
