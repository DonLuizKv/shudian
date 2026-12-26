import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../data/model/library.dart';
import '../../domain/shelves.dart';
import 'lectern.dart';
import 'shelf_row.dart';

/// Inicio: the lectern with what is in progress, then the shelves.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).value ?? Library();
    final lectern = lecternWorks(library);
    final shelves = buildShelves(library);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shudian'),
        actions: [
          IconButton(
            tooltip: 'Estantes',
            icon: const Icon(Icons.shelves),
            onPressed: () => context.push('/collections'),
          ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/work/new'),
        icon: const Icon(Icons.add),
        label: const Text('Añadir'),
      ),
      body: library.works.isEmpty && library.collections.isEmpty
          ? const _EmptyLibrary()
          : CustomScrollView(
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
            ),
    );
  }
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
