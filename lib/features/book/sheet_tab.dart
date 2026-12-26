import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../core/theme/shudian_themes.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/book_cover.dart';
import '../../core/widgets/book_hero.dart';
import '../../core/widgets/cover_image.dart';
import '../../data/model/enums.dart';
import '../../data/model/work.dart';
import '../../domain/library_repository.dart';

/// Bookmark 1: cover, status, progress and rating, editable in place.
class SheetTab extends ConsumerStatefulWidget {
  const SheetTab({super.key, required this.work, this.heroTag});

  final Work work;
  final Object? heroTag;

  @override
  ConsumerState<SheetTab> createState() => _SheetTabState();
}

class _SheetTabState extends ConsumerState<SheetTab> {
  /// Taps on − and + are gathered and saved as one change.
  int? _pendingProgress;
  Timer? _progressTimer;
  double? _draggingRating;

  /// Kept from the last build: [dispose] saves pending taps without [ref].
  LibraryRepository? _repository;

  Work get work => widget.work;

  Future<LibraryRepository> get _repo => ref.read(repositoryProvider.future);

  @override
  void dispose() {
    _progressTimer?.cancel();
    _saveProgress();
    super.dispose();
  }

  void _bumpProgress(int delta) {
    final current = _pendingProgress ?? work.progress.current;
    final total = work.progress.total;
    var next = current + delta;
    if (next < 0) next = 0;
    if (total != null && next > total) next = total;
    if (next == current) return;
    HapticFeedback.selectionClick();
    setState(() => _pendingProgress = next);
    _progressTimer?.cancel();
    _progressTimer = Timer(const Duration(milliseconds: 1200), _saveProgress);
  }

  void _saveProgress() {
    final pending = _pendingProgress;
    if (pending == null) return;
    _pendingProgress = null;
    final repo = _repository;
    final latest = repo?.work(work.id);
    if (repo == null || latest == null) return;
    if (pending == latest.progress.current) return;
    final total = latest.progress.total;
    // Reaching the end of something in progress finishes it.
    final finished =
        total != null &&
        pending >= total &&
        latest.status == WorkStatus.inProgress;
    // Starting something pending puts it in progress.
    final started = pending > 0 && latest.status == WorkStatus.planned;
    repo.updateWork(
      latest.copyWith(
        progress: latest.progress.copyWith(current: pending),
        status: finished
            ? WorkStatus.completed
            : started
            ? WorkStatus.inProgress
            : null,
      ),
    );
  }

  Future<void> _editProgress() async {
    final current = TextEditingController(
      text: '${_pendingProgress ?? work.progress.current}',
    );
    final total = TextEditingController(text: '${work.progress.total ?? ''}');
    final result = await showDialog<(int, int?)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Progreso'),
        content: Row(
          children: [
            Expanded(
              child: TextField(
                controller: current,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: work.progress.unit.plural,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('de'),
            ),
            Expanded(
              child: TextField(
                controller: total,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Total'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              int.tryParse(current.text) ?? 0,
              int.tryParse(total.text),
            )),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result == null) return;
    _progressTimer?.cancel();
    _pendingProgress = null;
    final (value, length) = result;
    final repo = await _repo;
    await repo.updateWork(
      work.copyWith(
        progress: work.progress.copyWith(current: value, total: length),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _repository = ref.watch(repositoryProvider).value;
    final palette = context.palette;
    final text = Theme.of(context).textTheme;
    final library = ref.watch(libraryProvider).value;
    final collections = (library?.collections.values.toList() ?? [])
      ..sort((a, b) => a.order.compareTo(b.order));
    final progress = work.progress.copyWith(
      current: _pendingProgress ?? work.progress.current,
    );
    final rating = _draggingRating ?? work.rating ?? 0;
    final openReread = work.rereads.any((r) => r.finishedAt == null);
    final muted = palette.ink.withValues(alpha: 0.65);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 24),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The cover keeps the colours of the shelf it comes from.
            Theme(
              data: buildTheme(ref.watch(themeIdProvider)),
              child: BookHero(
                tag: widget.heroTag ?? 'book-${work.id}',
                child: BookCover(
                  work: work,
                  width: 112,
                  image: ref.watch(coverImageProvider(work.cover.thumb)),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(work.title, style: text.headlineSmall),
                  if (work.altTitles.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      work.altTitles.join(' · '),
                      style: text.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(work.kind.label, style: text.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    'En la librería desde el ${formatDate(work.createdAt)}',
                    style: text.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Estado', style: text.titleSmall),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final status in WorkStatus.values)
              ChoiceChip(
                label: Text(status.label),
                selected: work.status == status,
                onSelected: (_) async {
                  if (status == work.status) return;
                  final repo = await _repo;
                  await repo.updateWork(work.copyWith(status: status));
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Progreso', style: text.titleSmall),
        Row(
          children: [
            IconButton(
              tooltip: 'Restar uno',
              icon: const Icon(Icons.remove),
              onPressed: progress.current > 0 ? () => _bumpProgress(-1) : null,
            ),
            Expanded(
              child: InkWell(
                onTap: _editProgress,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: minTapTarget),
                  child: Center(
                    child: Text(
                      formatProgress(progress),
                      style: text.titleMedium,
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Sumar uno',
              icon: const Icon(Icons.add),
              onPressed:
                  progress.total == null || progress.current < progress.total!
                  ? () => _bumpProgress(1)
                  : null,
            ),
          ],
        ),
        if (progress.total != null && progress.total! > 0)
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (progress.current / progress.total!).clamp(0.0, 1.0),
              minHeight: 4,
              color: palette.ink,
              backgroundColor: palette.ink.withValues(alpha: 0.15),
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text('Nota', style: text.titleSmall),
            const Spacer(),
            Text(
              rating == 0 ? 'Sin nota' : '${formatRating(rating)} / 10',
              style: text.titleMedium,
            ),
          ],
        ),
        Slider(
          value: rating,
          max: 10,
          divisions: 20,
          // On the page the accent is a fill, so the track uses the text colour.
          activeColor: palette.ink,
          thumbColor: palette.accent,
          label: rating == 0 ? 'Sin nota' : formatRating(rating),
          onChanged: (v) => setState(() => _draggingRating = v),
          onChangeEnd: (v) async {
            setState(() => _draggingRating = null);
            final value = v == 0 ? null : v;
            if (value == work.rating) return;
            final repo = await _repo;
            await repo.updateWork(work.copyWith(rating: value));
          },
        ),
        if (work.tags.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Etiquetas', style: text.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final tag in work.tags) Chip(label: Text(tag))],
          ),
        ],
        if (collections.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Estantes', style: text.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final c in collections)
                FilterChip(
                  label: Text(c.name),
                  selected: work.collectionIds.contains(c.id),
                  onSelected: (on) async {
                    final repo = await _repo;
                    await repo.updateWork(
                      work.copyWith(
                        collectionIds: on
                            ? [...work.collectionIds, c.id]
                            : work.collectionIds
                                  .where((id) => id != c.id)
                                  .toList(),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        Text('Relecturas', style: text.titleSmall),
        const SizedBox(height: 4),
        Text(switch (work.rereads.length) {
          0 => 'Ninguna todavía.',
          1 =>
            '1 relectura, desde el ${formatDate(work.rereads.first.startedAt)}.',
          final n =>
            '$n relecturas, la última desde el '
                '${formatDate(work.rereads.last.startedAt)}.',
        }, style: text.bodyMedium?.copyWith(color: muted)),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            icon: Icon(openReread ? Icons.check : Icons.replay),
            label: Text(
              openReread ? 'Terminar relectura' : 'Empezar relectura',
            ),
            onPressed: () async {
              final repo = await _repo;
              if (openReread) {
                await repo.finishReread(work.id);
              } else {
                await repo.startReread(work.id);
              }
            },
          ),
        ),
      ],
    );
  }
}
