import 'dart:isolate';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../data/backup/shudian_export.dart';
import '../../data/mihon/tachibk_reader.dart';
import '../../data/storage/migrations.dart';
import '../../domain/mihon_import.dart';
import '../../domain/shudian_merge.dart';
import 'merge_screen.dart';
import 'mihon_preview_screen.dart';

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<Uint8List?> _pick() async {
  final files = await FilePicker.pickFiles();
  if (files.isEmpty) return null;
  return files.single.readAsBytes();
}

/// Ajustes → Importar copia de Mihon: read the .tachibk off the main
/// thread and show what would change. Nothing is saved before confirming.
Future<void> importMihon(BuildContext context, WidgetRef ref) async {
  final bytes = await _pick();
  if (bytes == null || !context.mounted) return;
  final MihonLibrary mihon;
  try {
    mihon = await Isolate.run(() => mapMihonBackup(readTachibk(bytes)));
  } on MihonFormatException catch (e) {
    if (context.mounted) _say(context, e.message);
    return;
  }
  final repo = await ref.read(repositoryProvider.future);
  if (!context.mounted) return;
  final plan = planMihonImport(repo.library, mihon);
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MihonPreviewScreen(plan: plan)),
  );
}

String _today() {
  final d = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// Ajustes → Exportar mis datos: one file with the library, the history
/// and the settings, saved where I choose.
Future<void> exportData(BuildContext context, WidgetRef ref) async {
  final repo = await ref.read(repositoryProvider.future);
  final export = await repo.exportData(settings: ref.read(settingsProvider));
  final bytes = await Isolate.run(
    () => Uint8List.fromList(encodeExport(export)),
  );
  final saved = await FilePicker.saveFile(
    fileName: 'shudian-${_today()}.$exportExtension',
    bytes: bytes,
  );
  if (saved != null && context.mounted) {
    final kb = (bytes.length / 1024).ceil();
    _say(context, 'Exportación guardada ($kb KB).');
  }
}

/// Ajustes → Importar mis datos. On an empty library the export comes in
/// as it was, history included. Otherwise it is merged and conflicts are
/// shown before saving.
Future<void> importData(BuildContext context, WidgetRef ref) async {
  final bytes = await _pick();
  if (bytes == null || !context.mounted) return;
  final ShudianExport export;
  try {
    export = await Isolate.run(() => decodeExport(bytes));
  } on ExportFormatException catch (e) {
    if (context.mounted) _say(context, e.message);
    return;
  } on NewerSchemaException catch (e) {
    if (context.mounted) _say(context, '$e');
    return;
  }
  final repo = await ref.read(repositoryProvider.future);
  if (!context.mounted) return;

  if (repo.isEmpty) {
    final n = export.library.works.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurar la exportación'),
        content: Text(
          'Tu librería está vacía. Se traen $n obras con todo su historial '
          'y tus ajustes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await repo.restoreAll(export);
    final settings = export.settings;
    if (settings != null) {
      await ref.read(settingsProvider.notifier).update((_) => settings);
    }
    if (context.mounted) _say(context, 'Librería restaurada: $n obras.');
    return;
  }

  final plan = planMerge(
    repo.library,
    (await repo.exportData()).history,
    export,
  );
  if (!context.mounted) return;
  if (plan.isEmpty) {
    _say(context, 'Nada nuevo: tu librería ya tiene todo lo de este archivo.');
    return;
  }
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => MergeScreen(plan: plan)));
}
