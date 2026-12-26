import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/motion.dart';
import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../core/theme/theme_provider.dart';
import '../../data/model/work.dart';
import 'comments_tab.dart';
import 'history_tab.dart';
import 'related_tab.dart';
import 'sheet_tab.dart';

/// The four bookmarks of an open book.
enum BookTab {
  sheet('Ficha', Icons.menu_book_outlined),
  comments('Comentarios', Icons.edit_note),
  history('Historial', Icons.history),
  related('Relacionados', Icons.hub_outlined);

  const BookTab(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// An open book: a page with bookmarks on its side.
class BookScreen extends ConsumerStatefulWidget {
  const BookScreen({super.key, required this.workId, this.heroTag});

  final String workId;
  final Object? heroTag;

  @override
  ConsumerState<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends ConsumerState<BookScreen> {
  BookTab _tab = BookTab.sheet;

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider).value;
    final work = library?.works[widget.workId];
    if (work == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Esta obra ya no está en la librería.')),
      );
    }
    final palette = context.palette;
    final pageTheme = buildPageTheme(ref.watch(themeIdProvider));
    return Scaffold(
      appBar: AppBar(
        title: Text(work.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/work/${work.id}/edit'),
          ),
          PopupMenuButton<String>(
            tooltip: 'Más',
            onSelected: (action) {
              if (action == 'delete') _delete(work);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Text('Eliminar obra')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 4, 0, 12),
                decoration: BoxDecoration(
                  color: palette.page,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(6),
                    right: Radius.circular(14),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Theme(
                  data: pageTheme,
                  child: AnimatedSwitcher(
                    duration: motion(context, ref, shortDuration),
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: _content(work),
                    ),
                  ),
                ),
              ),
            ),
            _Bookmarks(
              current: _tab,
              onSelect: (tab) => setState(() => _tab = tab),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(Work work) => switch (_tab) {
    BookTab.sheet => SheetTab(work: work, heroTag: widget.heroTag),
    BookTab.comments => CommentsTab(work: work),
    BookTab.history => HistoryTab(work: work),
    BookTab.related => RelatedTab(work: work),
  };

  Future<void> _delete(Work work) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar esta obra?'),
        content: Text(
          '«${work.title}» sale de la librería. Queda en el historial, '
          'desde donde se puede restaurar.',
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
    );
    if (ok != true || !mounted) return;
    final repo = await ref.read(repositoryProvider.future);
    await repo.deleteWork(work.id);
    if (mounted) context.pop();
  }
}

/// Bookmarks sticking out of the right edge of the page. They sit in the
/// lower half, where the thumb reaches.
class _Bookmarks extends StatelessWidget {
  const _Bookmarks({required this.current, required this.onSelect});

  final BookTab current;
  final ValueChanged<BookTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: 52,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          for (final tab in BookTab.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                selected: tab == current,
                button: true,
                label: tab.label,
                excludeSemantics: true,
                child: Tooltip(
                  message: tab.label,
                  child: InkWell(
                    onTap: () => onSelect(tab),
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(10),
                    ),
                    child: Container(
                      width: 48,
                      height: 64,
                      decoration: BoxDecoration(
                        color: tab == current
                            ? palette.accent
                            : palette.surface(0.16),
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(10),
                        ),
                      ),
                      child: Icon(
                        tab.icon,
                        color: tab == current ? palette.onAccent : palette.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
