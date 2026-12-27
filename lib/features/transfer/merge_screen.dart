import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../data/model/library.dart';
import '../../domain/history_text.dart';
import '../../domain/shudian_merge.dart';

/// Importing an export into a library with data: what comes in on its
/// own, and the conflicts I settle before saving.
class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({super.key, required this.plan});

  final MergePlan plan;

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  final Map<String, ConflictChoice> _works = {};
  final Map<String, ConflictChoice> _collections = {};
  final Set<String> _restore = {};
  bool _saving = false;

  MergePlan get plan => widget.plan;

  Future<void> _apply() async {
    setState(() => _saving = true);
    try {
      final repo = await ref.read(repositoryProvider.future);
      final changes = resolveMerge(
        plan,
        workChoices: _works,
        collectionChoices: _collections,
        restore: _restore,
      );
      await repo.applyImport(changes, message: 'Importado de una exportación');
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${changes.newWorks.length} obras nuevas, '
            '${changes.updatedWorks.length} actualizadas.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(libraryProvider).value ?? Library();
    final text = Theme.of(context).textTheme;
    final muted = context.palette.ink.withValues(alpha: 0.65);
    String value(String field, Object? v) => formatList(field, v, library);

    Widget title(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(t, style: text.titleMedium),
    );

    Widget choice<T>(
      T current,
      Map<T, String> options,
      ValueChanged<T> onChanged,
    ) => SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [
        for (final MapEntry(:key, :value) in options.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {current},
      onSelectionChanged: (s) => onChanged(s.first),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Importar exportación')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _apply,
            child: const Text('Guardar en mi librería'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              '${plan.newWorks.length} obras nuevas, '
              '${plan.mergedWorks.length} se completan sin conflictos y '
              '${plan.unchanged} ya están iguales. Lo que cambió en los dos '
              'lados aparece abajo: por defecto se queda lo tuyo.',
              style: TextStyle(color: muted),
            ),
          ),
          if (plan.conflicts.isNotEmpty) ...[
            title('Conflictos (${plan.conflicts.length})'),
            for (final c in plan.conflicts)
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.mine.title, style: text.titleSmall),
                      for (final f in c.fields) ...[
                        const SizedBox(height: 10),
                        Text(fieldLabel(f.field), style: text.labelLarge),
                        Text('Aquí: ${value(f.field, f.mine)}'),
                        Text('En el archivo: ${value(f.field, f.theirs)}'),
                        const SizedBox(height: 6),
                        choice(
                          _works['${c.mine.id}/${f.field}'] ??
                              ConflictChoice.mine,
                          {
                            ConflictChoice.mine: 'Lo mío',
                            ConflictChoice.theirs: 'El archivo',
                            if (f.canCombine) ConflictChoice.both: 'Ambos',
                          },
                          (v) => setState(
                            () => _works['${c.mine.id}/${f.field}'] = v,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
          if (plan.collectionConflicts.isNotEmpty) ...[
            title('Estantes renombrados'),
            for (final c in plan.collectionConflicts)
              ListTile(
                title: Text(
                  '«${c.mine.name}» aquí, «${c.theirs.name}» en el archivo',
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: choice(
                    _collections[c.mine.id] ?? ConflictChoice.mine,
                    {
                      ConflictChoice.mine: c.mine.name,
                      ConflictChoice.theirs: c.theirs.name,
                    },
                    (v) => setState(() => _collections[c.mine.id] = v),
                  ),
                ),
              ),
          ],
          if (plan.deletedHere.isNotEmpty) ...[
            title('Eliminadas aquí'),
            for (final w in plan.deletedHere)
              CheckboxListTile(
                value: _restore.contains(w.id),
                onChanged: (on) => setState(
                  () => on == true ? _restore.add(w.id) : _restore.remove(w.id),
                ),
                title: Text(w.title),
                subtitle: const Text('Recuperarla desde el archivo'),
              ),
          ],
          if (plan.newWorks.isNotEmpty) ...[
            title('Nuevas (${plan.newWorks.length})'),
            for (final w in plan.newWorks.take(200))
              ListTile(dense: true, title: Text(w.title)),
            if (plan.newWorks.length > 200)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('y ${plan.newWorks.length - 200} más.'),
              ),
          ],
        ],
      ),
    );
  }
}

/// A value of a conflict, lists included, in words.
String formatList(String field, Object? value, Library library) {
  if (value is List) {
    if (value.isEmpty) return 'vacío';
    return value.map((v) => formatValue(field, v, library)).join(', ');
  }
  return formatValue(field, value, library);
}
