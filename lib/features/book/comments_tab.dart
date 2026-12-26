import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../data/model/work.dart';

/// Bookmark 2: my dated comments, newest first. The field to write sits at
/// the bottom, within reach of the thumb.
class CommentsTab extends ConsumerStatefulWidget {
  const CommentsTab({super.key, required this.work});

  final Work work;

  @override
  ConsumerState<CommentsTab> createState() => _CommentsTabState();
}

class _CommentsTabState extends ConsumerState<CommentsTab> {
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final repo = await ref.read(repositoryProvider.future);
      await repo.addComment(widget.work.id, text);
      _text.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _edit(Comment comment) async {
    final controller = TextEditingController(text: comment.text);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar comentario'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: null,
          minLines: 3,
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
    if (result == null || result.trim().isEmpty) return;
    final repo = await ref.read(repositoryProvider.future);
    await repo.editComment(widget.work.id, comment.id, result);
  }

  Future<void> _delete(Comment comment) async {
    final repo = await ref.read(repositoryProvider.future);
    await repo.deleteComment(widget.work.id, comment.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Comentario eliminado. Sigue en el historial.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final comments = widget.work.comments.reversed.toList();
    return Column(
      children: [
        Expanded(
          child: comments.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Aún no has escrito nada sobre esta obra.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: palette.ink.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
                  itemCount: comments.length,
                  separatorBuilder: (_, _) => const Divider(height: 24),
                  itemBuilder: (context, i) {
                    final c = comments[i];
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.editedAt == null
                                    ? formatDateTime(c.createdAt)
                                    : '${formatDateTime(c.createdAt)} · editado',
                                style: text.labelSmall?.copyWith(
                                  color: palette.ink.withValues(alpha: 0.6),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(c.text, style: text.bodyLarge),
                            ],
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Opciones',
                          onSelected: (action) =>
                              action == 'edit' ? _edit(c) : _delete(c),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Editar')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Eliminar'),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Escribe un comentario',
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton.filled(
                tooltip: 'Guardar comentario',
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.send),
                style: IconButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: palette.onAccent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
