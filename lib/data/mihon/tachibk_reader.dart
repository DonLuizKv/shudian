import 'dart:io';

import 'proto/mihon_backup.pb.dart';

/// Raised when a file is not a Mihon backup.
class MihonFormatException implements Exception {
  MihonFormatException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Reads a `.tachibk`: a Mihon `Backup` message, gzip-compressed.
/// An uncompressed message is accepted too.
Backup readTachibk(List<int> bytes) {
  if (bytes.isEmpty) throw MihonFormatException('El archivo está vacío.');
  List<int> raw = bytes;
  final gzipped = bytes.length > 2 && bytes[0] == 0x1F && bytes[1] == 0x8B;
  if (gzipped) {
    try {
      raw = gzip.decode(bytes);
    } on FormatException {
      throw MihonFormatException('El archivo está dañado (gzip).');
    }
  }
  try {
    return Backup.fromBuffer(raw);
  } catch (_) {
    throw MihonFormatException(
      'No es una copia de seguridad de Mihon (.tachibk).',
    );
  }
}
