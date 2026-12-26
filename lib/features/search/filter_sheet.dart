import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../data/model/enums.dart';
import '../../data/model/library.dart';
import '../../domain/search.dart';
import 'search_state.dart';

Future<void> showFilterSheet(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => const _FilterSheet(),
);

/// Filters and order. Each change applies at once.
class _FilterSheet extends ConsumerWidget {
  const _FilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(workFilterProvider);
    final notifier = ref.read(workFilterProvider.notifier);
    final library = ref.watch(libraryProvider).value ?? Library();
    final collections = library.collections.values.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final tags = allTags(library).take(40).toList();
    final text = Theme.of(context).textTheme;

    Set<T> toggle<T>(Set<T> set, T value) =>
        set.contains(value) ? ({...set}..remove(value)) : {...set, value};

    Widget section(String title, List<Widget> chips) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleSmall),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: chips),
        ],
      ),
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              Expanded(child: Text('Filtros', style: text.titleLarge)),
              TextButton(
                onPressed: filter.filterCount == 0
                    ? null
                    : () => notifier.set(filter.clearFilters()),
                child: const Text('Quitar filtros'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          section('Ordenar por', [
            for (final s in WorkSort.values)
              ChoiceChip(
                label: Text(s.label),
                selected: filter.sort == s,
                onSelected: (_) => notifier.set(filter.copyWith(sort: s)),
              ),
          ]),
          section('Tipo', [
            for (final k in WorkKind.values)
              FilterChip(
                label: Text(k.label),
                selected: filter.kinds.contains(k),
                onSelected: (_) => notifier.set(
                  filter.copyWith(kinds: toggle(filter.kinds, k)),
                ),
              ),
          ]),
          section('Estado', [
            for (final s in WorkStatus.values)
              FilterChip(
                label: Text(s.label),
                selected: filter.statuses.contains(s),
                onSelected: (_) => notifier.set(
                  filter.copyWith(statuses: toggle(filter.statuses, s)),
                ),
              ),
          ]),
          section('Estante', [
            for (final c in collections)
              ChoiceChip(
                label: Text(c.name),
                selected: filter.collectionId == c.id,
                onSelected: (on) => notifier.set(
                  filter.copyWith(collectionId: on ? c.id : null),
                ),
              ),
            ChoiceChip(
              label: const Text('Sin estante'),
              selected: filter.collectionId == noCollection,
              onSelected: (on) => notifier.set(
                filter.copyWith(collectionId: on ? noCollection : null),
              ),
            ),
          ]),
          if (tags.isNotEmpty)
            section('Etiquetas', [
              for (final (tag, n) in tags)
                FilterChip(
                  label: Text('$tag · $n'),
                  selected: filter.tags.any(
                    (t) => normalize(t) == normalize(tag),
                  ),
                  onSelected: (on) => notifier.set(
                    filter.copyWith(
                      tags: on
                          ? {...filter.tags, tag}
                          : filter.tags
                                .where((t) => normalize(t) != normalize(tag))
                                .toSet(),
                    ),
                  ),
                ),
            ]),
          Row(
            children: [
              Text('Nota mínima', style: text.titleSmall),
              const Spacer(),
              Text(
                filter.minRating == null
                    ? 'Cualquiera'
                    : formatRating(filter.minRating!),
              ),
            ],
          ),
          Slider(
            value: filter.minRating ?? 0,
            max: 10,
            divisions: 20,
            label: filter.minRating == null
                ? 'Cualquiera'
                : formatRating(filter.minRating!),
            onChanged: (v) =>
                notifier.set(filter.copyWith(minRating: v == 0 ? null : v)),
          ),
        ],
      ),
    );
  }
}
