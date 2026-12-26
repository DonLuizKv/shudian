import 'dart:io';

import 'package:material_ui/material_ui.dart' show Size, TextField;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/app.dart';
import 'package:shudian/core/providers.dart';
import 'package:shudian/core/widgets/book_spine.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/settings.dart';
import 'package:shudian/domain/library_repository.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shudian_app_');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    // A common phone: 1080 x 2400 px.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    // File work only completes in real time, so the library is opened here.
    final repo = (await tester.runAsync(() => LibraryRepository.open(dir)))!;
    addTearDown(() => tester.runAsync(repo.close));
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          dataDirProvider.overrideWithValue(dir),
          repositoryProvider.overrideWith((ref) => repo),
          // Without animations every transition is instant.
          initialSettingsProvider.overrideWithValue(
            const Settings(animations: false),
          ),
        ],
        child: const ShudianApp(),
      ),
    );
    // Opening the library touches real files.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('an empty library invites to add a work', (tester) async {
    await pumpApp(tester);
    expect(find.text('Tu librería está vacía'), findsOneWidget);
    expect(find.text('Añadir'), findsOneWidget);
  });

  testWidgets('works appear as spines and open as a book', (tester) async {
    await tester.runAsync(() async {
      final repo = await LibraryRepository.open(dir);
      final shelf = await repo.createCollection('Favoritos');
      await repo.createWork(
        kind: WorkKind.anime,
        title: 'Mushishi',
        collectionIds: [shelf.id],
      );
      await repo.createWork(
        kind: WorkKind.manga,
        title: 'Yotsuba',
        status: WorkStatus.inProgress,
      );
      await repo.close();
    });
    await pumpApp(tester);

    expect(find.text('En el atril'), findsOneWidget);
    expect(find.text('Favoritos'), findsOneWidget);
    expect(find.text('Sin estante'), findsOneWidget);
    expect(find.byType(BookSpine), findsNWidgets(2));

    await tester.tap(find.bySemanticsLabel('Mushishi, Pendiente'));
    await tester.pumpAndSettle();
    expect(find.text('Estado'), findsOneWidget);
    expect(find.text('Visto, no lo recuerdo'), findsOneWidget);

    // Every bookmark is reachable and at least 48 dp tall.
    for (final label in ['Ficha', 'Comentarios', 'Historial', 'Relacionados']) {
      final size = tester.getSize(find.bySemanticsLabel(label));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    await tester.tap(find.bySemanticsLabel('Comentarios'));
    await tester.pumpAndSettle();
    expect(
      find.text('Aún no has escrito nada sobre esta obra.'),
      findsOneWidget,
    );
  });

  testWidgets('the search bar filters the library as I type', (tester) async {
    await tester.runAsync(() async {
      final repo = await LibraryRepository.open(dir);
      await repo.createWork(kind: WorkKind.anime, title: 'Pokémon');
      await repo.createWork(kind: WorkKind.anime, title: 'Mushishi');
      await repo.close();
    });
    await pumpApp(tester);
    expect(find.byType(BookSpine), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'pokemon');
    await tester.pumpAndSettle();
    expect(find.text('1 obra encontrada'), findsOneWidget);
    expect(find.text('Pokémon'), findsOneWidget);
    expect(find.text('Mushishi'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Nada coincide con la búsqueda.'), findsOneWidget);
  });
}
