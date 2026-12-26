import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router/router.dart';
import '../../core/theme/shudian_themes.dart';
import '../../core/widgets/book_cover.dart';
import '../../core/widgets/book_hero.dart';
import '../../core/widgets/cover_image.dart';
import '../../data/model/work.dart';

/// The lectern: the works in progress, open on display, with a quick +1.
class Lectern extends StatelessWidget {
  const Lectern({super.key, required this.works});

  final List<Work> works;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      decoration: BoxDecoration(
        color: palette.surface(0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'En el atril',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 262,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: works.length,
              separatorBuilder: (_, _) => const SizedBox(width: 14),
              itemBuilder: (context, i) => _LecternBook(work: works[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _LecternBook extends ConsumerWidget {
  const _LecternBook({required this.work});

  final Work work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final tag = 'lectern-${work.id}';
    final p = work.progress;
    final done = p.total != null && p.current >= p.total!;
    return SizedBox(
      width: 120,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => openBook(context, work.id, heroTag: tag),
            child: BookHero(
              tag: tag,
              child: BookCover(
                work: work,
                width: 120,
                image: ref.watch(coverImageProvider(work.cover.thumb)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (p.total != null && p.total! > 0)
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: (p.current / p.total!).clamp(0.0, 1.0),
                minHeight: 3,
                backgroundColor: palette.ink.withValues(alpha: 0.15),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  p.total == null
                      ? '${p.current}'
                      : '${p.current} / ${p.total}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              IconButton(
                tooltip: 'Sumar un ${p.unit.singular}',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: done
                    ? null
                    : () async {
                        final repo = await ref.read(repositoryProvider.future);
                        await repo.updateWork(
                          work.copyWith(
                            progress: p.copyWith(current: p.current + 1),
                          ),
                        );
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
