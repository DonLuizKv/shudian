import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/model/collection.dart';

/// My collections (shelves): create, rename, reorder and delete.
class CollectionsScreen extends ConsumerWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).value;
    final collections = (library?.collections.values.toList() ?? [])
      ..sort((a, b) => a.order.compareTo(b.order));
    int count(Collection c) =>
        library?.works.values
            .where((w) => w.collectionIds.contains(c.id))
            .length ??
        0;

    return Scaffold(
      appBar: AppBar(title: const Text('Estantes')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo estante'),
        onPressed: () async {
          final name = await _askName(context, 'Nuevo estante');
          if (name == null) return;
          final repo = await ref.read(repositoryProvider.future);
          await repo.createCollection(name);
        },
      ),
      body: collections.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Sin estantes todavía. Las obras sin estante aparecen en '
                  '«Sin estante».',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: collections.length,
              onReorderItem: (from, to) async {
                final ids = collections.map((c) => c.id).toList();
                ids.insert(to, ids.removeAt(from));
                final repo = await ref.read(repositoryProvider.future);
                await repo.reorderCollections(ids);
              },
              itemBuilder: (context, i) {
                final c = collections[i];
                return ListTile(
                  key: ValueKey(c.id),
                  title: Text(c.name),
                  subtitle: Text('${count(c)} obras'),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Opciones',
                    onSelected: (action) async {
                      final repo = await ref.read(repositoryProvider.future);
                      if (!context.mounted) return;
                      if (action == 'rename') {
                        final name = await _askName(
                          context,
                          'Renombrar',
                          c.name,
                        );
                        if (name != null) {
                          await repo.renameCollection(c.id, name);
                        }
                      } else if (await _confirmDelete(context, c)) {
                        await repo.deleteCollection(c.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'rename', child: Text('Renombrar')),
                      PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
                );
              },
            ),
    );
  }

  static Future<String?> _askName(
    BuildContext context,
    String title, [
    String initial = '',
  ]) async {
    final controller = TextEditingController(text: initial);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Nombre'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    final clean = name?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }

  static Future<bool> _confirmDelete(
    BuildContext context,
    Collection c,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('¿Eliminar «${c.name}»?'),
          content: const Text(
            'Las obras siguen en la librería; si no están en otro estante, '
            'pasan a «Sin estante».',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      ) ??
      false;
}
