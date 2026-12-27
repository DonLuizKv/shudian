import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../data/model/library.dart';
import '../../domain/shelves.dart';
import '../search/search_bar.dart';
import '../search/search_state.dart';
import '../search/work_results.dart';
import '../updates/update_notice.dart';
import 'lectern.dart';
import 'shelf_row.dart';

/// How Inicio shows the library.
enum LibraryView {
  shelves('Estantes', Icons.shelves),
  list('Lista', Icons.view_list),
  grid('Cuadrícula', Icons.grid_view);

  const LibraryView(this.label, this.icon);

  final String label;
  final IconData icon;

  static LibraryView fromName(String name) =>
      values.firstWhere((v) => v.name == name, orElse: () => shelves);
}

/// Inicio: the search bar, the lectern with what is in progress, then the
/// shelves; or the library as a list or a grid.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).value ?? Library();
    final view = LibraryView.fromName(
      ref.watch(settingsProvider.select((s) => s.view)),
    );
    final filter = ref.watch(workFilterProvider);
    final empty = library.works.isEmpty && library.collections.isEmpty;

    final Widget body;
    if (empty) {
      body = const _EmptyLibrary();
    } else if (filter.isActive || view != LibraryView.shelves) {
      final works = ref.watch(searchResultsProvider);
      final header = _ResultsHeader(
        count: works.length,
        filtered: filter.isActive,
      );
      body = works.isEmpty && filter.isActive
          ? const Center(child: Text('Nada coincide con la búsqueda.'))
          : view == LibraryView.grid
          ? WorkGridView(works: works, header: header)
          : WorkListView(works: works, header: header);
    } else {
      final lectern = lecternWorks(library);
      final shelves = buildShelves(library);
      body = CustomScrollView(
        slivers: [
          if (lectern.isNotEmpty)
            SliverToBoxAdapter(child: Lectern(works: lectern)),
          SliverList.builder(
            itemCount: shelves.length,
            itemBuilder: (context, i) => ShelfRow(shelf: shelves[i]),
          ),
          // Room so the last shelf is not under the button.
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shudian'),
        actions: [
          PopupMenuButton<LibraryView>(
            tooltip: 'Vista',
            icon: Icon(view.icon),
            initialValue: view,
            onSelected: (v) => ref
                .read(settingsProvider.notifier)
                .update((s) => s.copyWith(view: v.name)),
            itemBuilder: (_) => [
              for (final v in LibraryView.values)
                PopupMenuItem(
                  value: v,
                  child: ListTile(
                    leading: Icon(v.icon),
                    title: Text(v.label),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'Estantes',
            icon: const Icon(Icons.collections_bookmark_outlined),
            onPressed: () => context.push('/collections'),
          ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
        bottom: empty ? null : const LibrarySearchBar(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/work/new'),
        icon: const Icon(Icons.add),
        label: const Text('Añadir'),
      ),
      body: Column(
        children: [
          const UpdateBanner(),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _ResultsHeader extends StatelessWidget {
  const _ResultsHeader({required this.count, required this.filtered});

  final int count;
  final bool filtered;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Text(
      switch ((count, filtered)) {
        (1, true) => '1 obra encontrada',
        (1, false) => '1 obra',
        (final n, true) => '$n obras encontradas',
        (final n, false) => '$n obras',
      },
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: context.palette.ink.withValues(alpha: 0.65)),
    ),
  );
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tu librería está vacía',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Añade una obra a mano o importa tu copia de Mihon desde Ajustes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.ink.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}
