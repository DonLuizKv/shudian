import 'dart:convert';
import 'dart:io';

import '../model/history_entry.dart';
import '../model/json.dart';
import '../model/library.dart';
import '../model/settings.dart';
import '../storage/migrations.dart';

/// Value of `format` in every export, to recognise the file.
const exportFormat = 'shudian-export';

/// File name extension of exports.
const exportExtension = 'shudian';

class ExportFormatException implements Exception {
  ExportFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// All my data in one file: the library, the whole history and the
/// settings. Thumbnails are left out: they come back from their addresses.
class ShudianExport {
  const ShudianExport({
    required this.library,
    required this.history,
    required this.exportedAt,
    this.settings,
  });

  final Library library;
  final List<HistoryEntry> history;
  final Settings? settings;
  final DateTime exportedAt;
}

/// The export as gzip-compressed JSON.
List<int> encodeExport(ShudianExport export) {
  final json = {
    'format': exportFormat,
    'schema': Library.schema,
    'exportedAt': encodeDate(export.exportedAt),
    'library': export.library.toJson(),
    'history': [for (final e in export.history) e.toJson()],
    if (export.settings != null) 'settings': export.settings!.toJson(),
  };
  return GZipCodec(level: 9).encode(utf8.encode(jsonEncode(json)));
}

ShudianExport decodeExport(List<int> bytes) {
  Json json;
  try {
    json = jsonDecode(utf8.decode(gzip.decode(bytes))) as Json;
  } catch (_) {
    throw ExportFormatException('No es una exportación de Shudian.');
  }
  if (json['format'] != exportFormat) {
    throw ExportFormatException('No es una exportación de Shudian.');
  }
  try {
    final library = Library.fromJson(migrateLibrary(json['library'] as Json));
    final history = [
      for (final e in json['history'] as List? ?? const [])
        HistoryEntry.fromJson(e as Json),
    ];
    return ShudianExport(
      library: library,
      history: history,
      exportedAt: decodeDate(json['exportedAt']),
      settings: json['settings'] == null
          ? null
          : Settings.fromJson(json['settings'] as Json),
    );
  } on NewerSchemaException {
    rethrow;
  } catch (error) {
    throw ExportFormatException('La exportación está dañada: $error');
  }
}
