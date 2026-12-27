import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/router/router.dart';
import '../../core/theme/shudian_themes.dart';
import '../../core/widgets/book_cover.dart';
import '../../core/widgets/book_hero.dart';
import '../../core/widgets/cover_image.dart';
import '../../data/model/work.dart';

/// Works as rows. Only the visible rows are built.
class WorkListView extends StatelessWidget {
  const WorkListView({super.key, required this.works, this.header});

  final List<Work> works;
  final Widget? header;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      if (header != null) SliverToBoxAdapter(child: header),
      SliverList.builder(
        itemCount: works.length,
        itemBuilder: (context, i) => _WorkRow(work: works[i]),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 96)),
    ],
  );
}

class _WorkRow extends ConsumerWidget {
  const _WorkRow({required this.work});

  final Work work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final tag = 'row-${work.id}';
    final muted = palette.ink.withValues(alpha: 0.65);
    return InkWell(
      onTap: () => openBook(context, work.id, heroTag: tag),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            BookHero(
              tag: tag,
              child: BookCover(
                work: work,
                width: 44,
                image: ref.watch(coverImageProvider(work.cover.url)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    work.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${work.kind.label} · ${work.status.label} · ${formatProgress(work.progress)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted),
                  ),
                ],
              ),
            ),
            if (work.rating != null)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  formatRating(work.rating!),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Works as covers in a grid. Only the visible covers are built.
class WorkGridView extends ConsumerWidget {
  const WorkGridView({super.key, required this.works, this.header});

  final List<Work> works;
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomScrollView(
    slivers: [
      if (header != null) SliverToBoxAdapter(child: header),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 128,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            // A 2:3 cover and one line of caption.
            childAspectRatio: 0.64,
          ),
          itemCount: works.length,
          itemBuilder: (context, i) {
            final work = works[i];
            final tag = 'grid-${work.id}';
            return LayoutBuilder(
              builder: (context, box) => InkWell(
                onTap: () => openBook(context, work.id, heroTag: tag),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BookHero(
                      tag: tag,
                      child: BookCover(
                        work: work,
                        width: box.maxWidth,
                        image: ref.watch(coverImageProvider(work.cover.url)),
                      ),
                    ),
                    // A composed cover already shows the title.
                    if (ref.watch(coverImageProvider(work.cover.url)) !=
                        null) ...[
                      const SizedBox(height: 4),
                      Text(
                        work.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 96)),
    ],
  );
}
