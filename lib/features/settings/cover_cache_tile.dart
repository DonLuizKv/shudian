import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/widgets/cover_image.dart';

/// Limits offered for the cover thumbnails, in megabytes.
const coverCacheLimits = [10, 25, 50, 100, 200, 500];

/// Size of the cover cache, its limit and a button to empty it.
class CoverCacheTile extends ConsumerStatefulWidget {
  const CoverCacheTile({super.key});

  @override
  ConsumerState<CoverCacheTile> createState() => _CoverCacheTileState();
}

class _CoverCacheTileState extends ConsumerState<CoverCacheTile> {
  @override
  Widget build(BuildContext context) {
    final limitMb = ref.watch(settingsProvider.select((s) => s.coverCacheMb));
    final cache = ref.watch(coverCacheProvider).value;
    final usedMb = cache == null ? 0.0 : cache.sizeBytes / (1024 * 1024);
    final index = coverCacheLimits
        .indexOf(limitMb)
        .clamp(0, coverCacheLimits.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text('Límite de miniaturas: $limitMb MB'),
          subtitle: Text(
            cache == null
                ? 'Calculando…'
                : '${cache.count} portadas, ${usedMb.toStringAsFixed(1)} MB. '
                      'Si se borran, vuelven a descargarse al verlas.',
          ),
        ),
        Slider(
          value: index.toDouble(),
          max: (coverCacheLimits.length - 1).toDouble(),
          divisions: coverCacheLimits.length - 1,
          label: '${coverCacheLimits[index]} MB',
          onChanged: (v) => ref
              .read(settingsProvider.notifier)
              .update(
                (s) => s.copyWith(coverCacheMb: coverCacheLimits[v.round()]),
              ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: OutlinedButton(
            onPressed: cache == null || cache.count == 0
                ? null
                : () async {
                    await cache.clear();
                    ref.invalidate(coverFileProvider);
                    setState(() {});
                  },
            child: const Text('Vaciar miniaturas'),
          ),
        ),
      ],
    );
  }
}
