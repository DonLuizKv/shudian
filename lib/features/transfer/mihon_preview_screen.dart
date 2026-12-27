import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../domain/mihon_import.dart';

/// Preview of a Mihon import: what is new, what gets updated and what
/// looks like a work I already have. Nothing is saved until "Importar".
class MihonPreviewScreen extends ConsumerStatefulWidget {
  const MihonPreviewScreen({super.key, required this.plan});

  final MihonImportPlan plan;

  @override
  ConsumerState<MihonPreviewScreen> createState() => _MihonPreviewScreenState();
}

class _MihonPreviewScreenState extends ConsumerState<MihonPreviewScreen> {
  late final Set<String> _included = {
    for (final i in widget.plan.items)
      if (i.action != ImportAction.unchanged) i.manga.key,
  };
  final Map<String, MatchChoice> _choices = {};
  bool _saving = false;

  MihonImportPlan get plan => widget.plan;

  int get _count => plan.items.where((i) {
    if (!_included.contains(i.manga.key)) return false;
    return switch (i.action) {
      ImportAction.unchanged => false,
      ImportAction.possibleMatch =>
        (_choices[i.manga.key] ?? MatchChoice.skip) != MatchChoice.skip,
      _ => true,
    };
  }).length;

  Future<void> _import() async {
    setState(() => _saving = true);
    try {
      final repo = await ref.read(repositoryProvider.future);
      final changes = applyPlan(
        repo.library,
        plan,
        included: _included,
        choices: _choices,
      );
      await repo.applyImport(changes, message: 'Importado de Mihon');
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
    final created = plan.of(ImportAction.create).toList();
    final updated = plan.of(ImportAction.update).toList();
    final matches = plan.of(ImportAction.possibleMatch).toList();
    final unchanged = plan.of(ImportAction.unchanged).length;
    final text = Theme.of(context).textTheme;
    final muted = context.palette.ink.withValues(alpha: 0.65);

    Widget header(String title, int n, [String? hint]) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$title ($n)', style: text.titleMedium),
          if (hint != null) Text(hint, style: TextStyle(color: muted)),
        ],
      ),
    );

    Widget check(ImportItem item, {List<String> lines = const []}) =>
        CheckboxListTile(
          value: _included.contains(item.manga.key),
          onChanged: (on) => setState(
            () => on == true
                ? _included.add(item.manga.key)
                : _included.remove(item.manga.key),
          ),
          title: Text(item.manga.title),
          subtitle: lines.isEmpty ? null : Text(lines.join('\n')),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Importar de Mihon')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving || _count == 0 ? null : _import,
            child: Text(_count == 0 ? 'Nada que importar' : 'Importar $_count'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Tus notas, comentarios, etiquetas, estado y estantes no se '
              'tocan: de Mihon solo se toma el progreso, el total de '
              'capítulos y la portada si no tenías.',
              style: TextStyle(color: muted),
            ),
          ),
          if (created.isNotEmpty) ...[
            header('Nuevas', created.length),
            for (final item in created)
              check(
                item,
                lines: [
                  '${item.manga.read} / ${item.manga.total ?? '?'} capítulos · ${item.manga.status.label}',
                  if (item.manga.categories.isNotEmpty)
                    'Estantes: ${item.manga.categories.join(', ')}',
                ],
              ),
          ],
          if (updated.isNotEmpty) ...[
            header('Actualizadas', updated.length),
            for (final item in updated) check(item, lines: item.changes),
          ],
          if (matches.isNotEmpty) ...[
            header(
              'Posibles coincidencias',
              matches.length,
              'Ya tienes una obra con este título. Elige qué hacer.',
            ),
            for (final item in matches)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.manga.title, style: text.titleSmall),
                    if (item.changes.isNotEmpty)
                      Text(
                        'Si la vinculas: ${item.changes.join(' · ')}',
                        style: TextStyle(color: muted),
                      ),
                    const SizedBox(height: 6),
                    SegmentedButton<MatchChoice>(
                      segments: const [
                        ButtonSegment(
                          value: MatchChoice.link,
                          label: Text('Es la misma'),
                        ),
                        ButtonSegment(
                          value: MatchChoice.createNew,
                          label: Text('Es otra'),
                        ),
                        ButtonSegment(
                          value: MatchChoice.skip,
                          label: Text('Omitir'),
                        ),
                      ],
                      selected: {_choices[item.manga.key] ?? MatchChoice.skip},
                      onSelectionChanged: (s) =>
                          setState(() => _choices[item.manga.key] = s.first),
                    ),
                  ],
                ),
              ),
          ],
          header('Sin cambios', unchanged),
          if (plan.notInLibrary > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${plan.notInLibrary} entradas de Mihon no están en su '
                'biblioteca (solo historial) y no se importan.',
                style: TextStyle(color: muted),
              ),
            ),
        ],
      ),
    );
  }
}
