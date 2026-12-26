import 'dart:convert';
import 'dart:io';

import '../model/json.dart';
import '../model/library.dart';
import 'atomic_file.dart';
import 'migrations.dart';

/// Raised when `library.json.gz` exists but cannot be read. The file is
/// left untouched so nothing is lost.
class CorruptLibraryException implements Exception {
  CorruptLibraryException(this.path, this.cause);

  final String path;
  final Object cause;

  @override
  String toString() => 'No se pudo leer $path: $cause';
}

/// `library.json.gz`: the current state of every card, gzip-compressed.
class LibraryStore {
  LibraryStore(Directory dir) : file = File('${dir.path}/library.json.gz');

  final File file;

  Future<Library> load() async {
    await removeLeftoverTemp(file);
    if (!await file.exists()) return Library();
    try {
      final bytes = gzip.decode(await file.readAsBytes());
      final json = jsonDecode(utf8.decode(bytes)) as Json;
      return Library.fromJson(migrateLibrary(json));
    } on NewerSchemaException {
      rethrow;
    } catch (error) {
      throw CorruptLibraryException(file.path, error);
    }
  }

  Future<void> save(Library library) async {
    final bytes = utf8.encode(jsonEncode(library.toJson()));
    await writeAtomic(file, GZipCodec(level: 9).encode(bytes));
  }
}
