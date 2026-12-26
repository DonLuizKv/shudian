import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/router/router.dart';
import '../../data/model/enums.dart';
import '../../data/model/work.dart';

/// Add a work by hand ([workId] null) or edit one.
class WorkEditorScreen extends ConsumerStatefulWidget {
  const WorkEditorScreen({super.key, this.workId});

  final String? workId;

  @override
  ConsumerState<WorkEditorScreen> createState() => _WorkEditorScreenState();
}

class _WorkEditorScreenState extends ConsumerState<WorkEditorScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _altTitles = TextEditingController();
  final _current = TextEditingController();
  final _total = TextEditingController();
  final _tags = TextEditingController();
  final _coverUrl = TextEditingController();
  final _message = TextEditingController();

  WorkKind _kind = WorkKind.anime;
  ProgressUnit _unit = WorkKind.anime.defaultUnit;
  WorkStatus _status = WorkStatus.planned;
  double _rating = 0;
  Set<String> _collections = {};
  Work? _original;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final id = widget.workId;
    if (id == null) return;
    final work = ref.read(libraryProvider).value?.works[id];
    if (work == null) return;
    _original = work;
    _title.text = work.title;
    _altTitles.text = work.altTitles.join(', ');
    _current.text = '${work.progress.current}';
    _total.text = '${work.progress.total ?? ''}';
    _tags.text = work.tags.join(', ');
    _coverUrl.text = work.cover.url ?? '';
    _kind = work.kind;
    _unit = work.progress.unit;
    _status = work.status;
    _rating = work.rating ?? 0;
    _collections = {...work.collectionIds};
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _altTitles,
      _current,
      _total,
      _tags,
      _coverUrl,
      _message,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  static List<String> _split(String text) =>
      text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      final repo = await ref.read(repositoryProvider.future);
      final progress = Progress(
        current: int.tryParse(_current.text) ?? 0,
        total: int.tryParse(_total.text),
        unit: _unit,
      );
      final url = _coverUrl.text.trim();
      final original = _original;
      final message = _message.text.trim().isEmpty
          ? null
          : _message.text.trim();
      if (original == null) {
        final work = await repo.createWork(
          kind: _kind,
          title: _title.text,
          altTitles: _split(_altTitles.text),
          status: _status,
          progress: progress,
          rating: _rating == 0 ? null : _rating,
          tags: _split(_tags.text),
          collectionIds: _collections.toList(),
          cover: Cover(url: url.isEmpty ? null : url),
          message: message,
        );
        if (!mounted) return;
        context.pop();
        openBook(context, work.id);
      } else {
        await repo.updateWork(
          original.copyWith(
            kind: _kind,
            title: _title.text.trim(),
            altTitles: _split(_altTitles.text),
            status: _status,
            progress: progress,
            rating: _rating == 0 ? null : _rating,
            tags: _split(_tags.text),
            collectionIds: [
              ...original.collectionIds.where(_collections.contains),
              ..._collections.where(
                (id) => !original.collectionIds.contains(id),
              ),
            ],
            cover: Cover(
              url: url.isEmpty ? null : url,
              // A new address needs a new thumbnail.
              thumb: url == original.cover.url ? original.cover.thumb : null,
            ),
          ),
          message: message,
        );
        if (mounted) context.pop();
      }
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${e.message}')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final collections =
        (ref.watch(libraryProvider).value?.collections.values.toList() ?? [])
          ..sort((a, b) => a.order.compareTo(b.order));
    final editing = _original != null;
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar obra' : 'Añadir obra')),
      // The main action stays at the bottom, where the thumb reaches.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(editing ? 'Guardar cambios' : 'Añadir a la librería'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<WorkKind>(
              segments: [
                for (final k in WorkKind.values)
                  ButtonSegment(value: k, label: Text(k.label)),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() {
                if (_unit == _kind.defaultUnit) _unit = s.first.defaultUnit;
                _kind = s.first;
              }),
            ),
            gap,
            TextFormField(
              controller: _title,
              autofocus: !editing,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Escribe el título' : null,
            ),
            gap,
            TextFormField(
              controller: _altTitles,
              decoration: const InputDecoration(
                labelText: 'Otros títulos',
                helperText: 'Separados por comas',
              ),
            ),
            gap,
            DropdownButtonFormField<WorkStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: [
                for (final s in WorkStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (s) => setState(() => _status = s ?? _status),
            ),
            gap,
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _current,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Llevo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _total,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'De un total de',
                    ),
                    validator: (v) {
                      final total = int.tryParse(v ?? '');
                      final current = int.tryParse(_current.text) ?? 0;
                      return total != null && current > total
                          ? 'Menor que lo que llevas'
                          : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButton<ProgressUnit>(
                  value: _unit,
                  items: [
                    for (final u in ProgressUnit.values)
                      DropdownMenuItem(value: u, child: Text(u.plural)),
                  ],
                  onChanged: (u) => setState(() => _unit = u ?? _unit),
                ),
              ],
            ),
            gap,
            Row(
              children: [
                Text('Nota', style: text.titleSmall),
                const Spacer(),
                Text(
                  _rating == 0 ? 'Sin nota' : '${formatRating(_rating)} / 10',
                ),
              ],
            ),
            Slider(
              value: _rating,
              max: 10,
              divisions: 20,
              label: _rating == 0 ? 'Sin nota' : formatRating(_rating),
              onChanged: (v) => setState(() => _rating = v),
            ),
            TextFormField(
              controller: _tags,
              decoration: const InputDecoration(
                labelText: 'Etiquetas',
                helperText: 'Separadas por comas',
              ),
            ),
            gap,
            TextFormField(
              controller: _coverUrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Dirección de la portada',
              ),
              validator: (v) {
                final url = (v ?? '').trim();
                if (url.isEmpty) return null;
                final uri = Uri.tryParse(url);
                return uri == null ||
                        !(uri.isScheme('https') || uri.isScheme('http'))
                    ? 'Debe empezar por https://'
                    : null;
              },
            ),
            if (collections.isNotEmpty) ...[
              gap,
              Text('Estantes', style: text.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in collections)
                    FilterChip(
                      label: Text(c.name),
                      selected: _collections.contains(c.id),
                      onSelected: (on) => setState(
                        () => on
                            ? _collections.add(c.id)
                            : _collections.remove(c.id),
                      ),
                    ),
                ],
              ),
            ],
            gap,
            TextFormField(
              controller: _message,
              decoration: const InputDecoration(
                labelText: 'Mensaje para el historial',
                helperText: 'Opcional',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
