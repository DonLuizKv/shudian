import 'package:material_ui/material_ui.dart';

import '../../core/router/router.dart';
import '../../core/theme/shudian_themes.dart';
import '../../core/widgets/book_spine.dart';
import '../../domain/shelves.dart';

const _shelfHeight = 168.0;

/// One shelf: its name and the spines side by side, scrolling sideways.
/// Only the spines on screen are built.
class ShelfRow extends StatelessWidget {
  const ShelfRow({super.key, required this.shelf});

  final Shelf shelf;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(shelf.name, style: text.titleMedium)),
                Text(
                  '${shelf.works.length}',
                  style: text.labelMedium?.copyWith(
                    color: palette.ink.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          RepaintBoundary(
            child: SizedBox(
              height: _shelfHeight,
              child: shelf.works.isEmpty
                  ? Center(
                      child: Text(
                        'Estante vacío',
                        style: TextStyle(
                          color: palette.ink.withValues(alpha: 0.5),
                        ),
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: shelf.works.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 3),
                      itemBuilder: (context, i) {
                        final work = shelf.works[i];
                        final tag = 'spine-${shelf.key}-${work.id}';
                        return BookSpine(
                          work: work,
                          shelfHeight: _shelfHeight,
                          heroTag: tag,
                          onTap: () => openBook(context, work.id, heroTag: tag),
                        );
                      },
                    ),
            ),
          ),
          // The plank the books stand on.
          Container(
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: palette.surface(0.22),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
