import 'dart:io';

/// Writes [bytes] to [target] without ever leaving it half written: the
/// data goes to a temporary file next to it, is flushed to disk and then
/// renamed over [target]. A crash keeps either the old or the new file.
Future<void> writeAtomic(File target, List<int> bytes) async {
  await target.parent.create(recursive: true);
  final temp = File('${target.path}.tmp');
  final handle = await temp.open(mode: FileMode.write);
  try {
    await handle.writeFrom(bytes);
    await handle.flush();
  } finally {
    await handle.close();
  }
  await temp.rename(target.path);
}

/// Removes a temporary file left by a write interrupted before its rename.
Future<void> removeLeftoverTemp(File target) async {
  final temp = File('${target.path}.tmp');
  if (await temp.exists()) await temp.delete();
}
