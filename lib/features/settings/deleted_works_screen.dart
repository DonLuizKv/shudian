import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../data/model/history_entry.dart';
import '../../data/model/json.dart';

final _deletedProvider = FutureProvider<List<HistoryEntry>>((ref) async {
  ref.watch(libraryProvider);
  final repo = await ref.watch(repositoryProvider.future);
  return repo.deletedWorks();
});

/// Works taken out of the library. Their history is kept, so they can
/// come back as they were.
class DeletedWorksScreen extends ConsumerWidget {
  const DeletedWorksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleted = ref.watch(_deletedProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Obras eliminadas')),
      body: switch (deleted) {
        AsyncData(value: final entries) when entries.isEmpty => const Center(
          child: Text('No has eliminado ninguna obra.'),
        ),
        AsyncData(value: final entries) => ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, i) {
            final entry = entries[i];
            final title = (entry.oldValue as Json?)?['title'] as String? ?? '';
            return ListTile(
              title: Text(title),
              subtitle: Text('Eliminada el ${formatDateTime(entry.at)}'),
              trailing: TextButton(
                child: const Text('Recuperar'),
                onPressed: () async {
                  final repo = await ref.read(repositoryProvider.future);
                  await repo.restore(entry.seq);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('«$title» vuelve a la librería.')),
                  );
                },
              ),
            );
          },
        ),
        AsyncError(:final error) => Center(child: Text('$error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
