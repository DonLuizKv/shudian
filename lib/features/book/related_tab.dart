import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/router/router.dart';
import '../../core/theme/shudian_themes.dart';
import '../../data/model/enums.dart';
import '../../data/model/library.dart';
import '../../data/model/work.dart';
import '../../domain/shelves.dart';

/// Bookmark 4: sequels, adaptations and works with tags in common.
class RelatedTab extends ConsumerWidget {
  const RelatedTab({super.key, required this.work});

  final Work work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider).value ?? Library();
    final related = relatedWorks(library, work);
    final palette = context.palette;
    final muted = palette.ink.withValues(alpha: 0.65);
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 24),
      children: [
        if (related.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Nada relacionado todavía. Añade una relación o etiquetas.',
              style: TextStyle(color: muted),
            ),
          ),
        for (final r in related)
          ListTile(
            title: Text(r.work.title),
            subtitle: Text(
              r.relation != null
                  ? r.relation!.label
                  : 'Etiquetas: ${r.sharedTags.join(', ')}',
              style: TextStyle(color: muted),
            ),
            trailing:
                r.relation != null &&
                    work.relations.any((x) => x.workId == r.work.id)
                ? IconButton(
                    tooltip: 'Quitar relación',
                    icon: const Icon(Icons.link_off),
                    onPressed: () async {
                      final repo = await ref.read(repositoryProvider.future);
                      await repo.updateWork(
                        work.copyWith(
                          relations: work.relations
                              .where((x) => x.workId != r.work.id)
                              .toList(),
                        ),
                      );
                    },
                  )
                : null,
            onTap: () => openBook(context, r.work.id),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.add_link),
              label: const Text('Añadir relación'),
              onPressed: () => _addRelation(context, ref, library),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addRelation(
    BuildContext context,
    WidgetRef ref,
    Library library,
  ) async {
    final picked = await showModalBottomSheet<(Work, RelationType)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RelationPicker(
        candidates: library.works.values.where((w) => w.id != work.id).toList()
          ..sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
          ),
      ),
    );
    if (picked == null) return;
    final (other, type) = picked;
    final repo = await ref.read(repositoryProvider.future);
    await repo.updateWork(
      work.copyWith(
        relations: [
          ...work.relations.where((x) => x.workId != other.id),
          Relation(workId: other.id, type: type),
        ],
      ),
    );
  }
}

class _RelationPicker extends StatefulWidget {
  const _RelationPicker({required this.candidates});

  final List<Work> candidates;

  @override
  State<_RelationPicker> createState() => _RelationPickerState();
}

class _RelationPickerState extends State<_RelationPicker> {
  String _query = '';
  RelationType _type = RelationType.sequel;

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final matches = widget.candidates
        .where((w) => w.title.toLowerCase().contains(query))
        .take(50)
        .toList();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (final t in RelationType.values)
                      ChoiceChip(
                        label: Text(t.label),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Buscar obra',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: matches.length,
                  itemBuilder: (context, i) => ListTile(
                    title: Text(matches[i].title),
                    subtitle: Text(matches[i].kind.label),
                    onTap: () => Navigator.pop(context, (matches[i], _type)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
