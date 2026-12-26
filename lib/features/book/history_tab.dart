import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../core/theme/theme_provider.dart';
import '../../data/model/history_entry.dart';
import '../../data/model/library.dart';
import '../../data/model/work.dart';
import '../../domain/history_text.dart';

/// History of one work, re-read after every change of the library.
final workHistoryProvider = FutureProvider.family<List<HistoryEntry>, String>((
  ref,
  workId,
) async {
  ref.watch(libraryProvider);
  final repo = await ref.watch(repositoryProvider.future);
  return repo.historyOf(workId);
});

/// Bookmark 3: the changes of the work, newest first. Each save is one
/// group; it can get a message, and its values can be restored.
class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key, required this.work});

  final Work work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(workHistoryProvider(work.id));
    final library = ref.watch(libraryProvider).value ?? Library();
    final palette = context.palette;
    return switch (history) {
      AsyncData(:final value) => _list(context, ref, value, library, palette),
      AsyncError(:final error) => Center(child: Text('$error')),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  Widget _list(
    BuildContext context,
    WidgetRef ref,
    List<HistoryEntry> history,
    Library library,
    ShudianPalette palette,
  ) {
    final groups = groupHistory(history);
    final lineColor = paletteOf(ref.watch(themeIdProvider)).accentIsInk
        ? palette.accent
        : palette.ink;
    final text = Theme.of(context).textTheme;
    final muted = palette.ink.withValues(alpha: 0.65);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 24),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const Divider(height: 20),
      itemBuilder: (context, i) {
        final group = groups[i];
        final message = groupMessage(group, history);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDateTime(group.first.at),
                    style: text.labelSmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 4),
                  for (final entry in group) ...[
                    _EntryLine(entry: entry, library: library),
                    const SizedBox(height: 2),
                  ],
                  if (message != null)
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.only(left: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          // A thin line: the accent only where it may be ink.
                          left: BorderSide(color: lineColor, width: 3),
                        ),
                      ),
                      child: Text(
                        message,
                        style: text.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<_Action>(
              tooltip: 'Opciones del cambio',
              onSelected: (action) =>
                  _run(context, ref, action, group, message),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: (_ActionKind.note, null),
                  child: Text(
                    message == null ? 'Añadir mensaje' : 'Cambiar mensaje',
                  ),
                ),
                for (final entry in group)
                  if (canRestore(entry)) ...[
                    PopupMenuItem(
                      value: (_ActionKind.restoreOld, entry),
                      child: Text(_restoreLabel(entry, library)),
                    ),
                    if (entry.op == HistoryOp.set)
                      PopupMenuItem(
                        value: (_ActionKind.restoreNew, entry),
                        child: Text(
                          'Volver a ${fieldLabel(entry.field!).toLowerCase()}: '
                          '${formatValue(entry.field, entry.newValue, library)}',
                        ),
                      ),
                  ],
              ],
            ),
          ],
        );
      },
    );
  }

  static String _restoreLabel(HistoryEntry entry, Library library) =>
      switch (entry.op) {
        HistoryOp.set =>
          'Volver a ${fieldLabel(entry.field!).toLowerCase()}: '
              '${formatValue(entry.field, entry.oldValue, library)}',
        HistoryOp.add =>
          'Deshacer: ${describeEntry(entry, library).title.toLowerCase()}',
        HistoryOp.remove =>
          'Recuperar: ${formatValue(entry.field, entry.oldValue, library)}',
        HistoryOp.update => 'Volver a la versión anterior',
        HistoryOp.delete => 'Recuperar la obra',
        HistoryOp.create => 'Eliminar la obra',
        HistoryOp.note => '',
      };

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    _Action action,
    List<HistoryEntry> group,
    String? message,
  ) async {
    final repo = await ref.read(repositoryProvider.future);
    final (kind, entry) = action;
    if (kind == _ActionKind.note) {
      if (!context.mounted) return;
      final text = await _askMessage(context, message);
      if (text != null) await repo.addNote(group.first.seq, text);
      return;
    }
    try {
      await repo.restore(
        entry!.seq,
        useNewValue: kind == _ActionKind.restoreNew,
        message: 'Restaurado del cambio del ${formatDateTime(entry.at)}',
      );
    } on StateError catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo restaurar: ${e.message}')),
      );
    }
  }

  static Future<String?> _askMessage(
    BuildContext context,
    String? current,
  ) async {
    final controller = TextEditingController(text: current ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mensaje del cambio'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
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
    final clean = result?.trim();
    return clean == null || clean.isEmpty ? null : clean;
  }
}

enum _ActionKind { note, restoreOld, restoreNew }

typedef _Action = (_ActionKind, HistoryEntry?);

class _EntryLine extends StatelessWidget {
  const _EntryLine({required this.entry, required this.library});

  final HistoryEntry entry;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final described = describeEntry(entry, library);
    final text = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: described.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (described.detail != null) TextSpan(text: '  ${described.detail}'),
          if (entry.restoredFrom != null)
            const TextSpan(
              text: '  (restaurado)',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
        ],
      ),
      style: text.bodyMedium,
    );
  }
}
