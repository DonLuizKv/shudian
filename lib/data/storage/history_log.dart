import 'dart:convert';
import 'dart:io';

import '../model/history_entry.dart';
import '../model/json.dart';
import 'atomic_file.dart';

/// The history: `history.jsonl` with one change per line, and the older
/// blocks compressed in `history/<first>-<last>.jsonl.gz`.
///
/// Lines are only appended. When `history.jsonl` passes [rotateAtBytes]
/// it is compressed into a block and starts again empty.
class HistoryLog {
  HistoryLog(Directory dir, {this.rotateAtBytes = 256 * 1024})
    : live = File('${dir.path}/history.jsonl'),
      blocksDir = Directory('${dir.path}/history');

  final File live;
  final Directory blocksDir;
  final int rotateAtBytes;

  static final _blockName = RegExp(r'^(\d{8})-(\d{8})\.jsonl\.gz$');

  /// Puts the files back in a consistent state after a crash: drops a last
  /// line left half written, and the lines a rotation had already copied
  /// into a block before it could empty `history.jsonl`.
  Future<void> repair() async {
    if (!await live.exists()) return;
    final bytes = await live.readAsBytes();
    var end = bytes.length;
    while (end > 0 && bytes[end - 1] != 0x0A) {
      end--;
    }
    final lastInBlocks = (await _blocks()).lastOrNull?.last ?? 0;
    final lines = _parse(utf8.decode(bytes.sublist(0, end)));
    final kept = lines.where((e) => e.seq > lastInBlocks).toList();
    if (end == bytes.length && kept.length == lines.length) return;
    if (kept.isEmpty) {
      await live.delete();
    } else {
      await writeAtomic(live, utf8.encode(_encode(kept)));
    }
  }

  /// Adds [entries] at the end, flushed to disk before returning.
  Future<void> append(List<HistoryEntry> entries) async {
    if (entries.isEmpty) return;
    final handle = await live.open(mode: FileMode.append);
    try {
      await handle.writeString(_encode(entries));
      await handle.flush();
    } finally {
      await handle.close();
    }
    if (await live.length() >= rotateAtBytes) await rotate();
  }

  /// Compresses `history.jsonl` into a block.
  Future<void> rotate() async {
    if (!await live.exists()) return;
    final bytes = await live.readAsBytes();
    final entries = _parse(utf8.decode(bytes));
    if (entries.isEmpty) return;
    final name =
        '${_pad(entries.first.seq)}-${_pad(entries.last.seq)}.jsonl.gz';
    await writeAtomic(
      File('${blocksDir.path}/$name'),
      GZipCodec(level: 9).encode(bytes),
    );
    await live.delete();
  }

  /// Entries with a `seq` greater than [seq], in order. Only the blocks
  /// that can contain them are read.
  Future<List<HistoryEntry>> readAfter(int seq) async {
    final result = <HistoryEntry>[];
    for (final block in await _blocks()) {
      if (block.last <= seq) continue;
      result.addAll((await _readBlock(block.file)).where((e) => e.seq > seq));
    }
    result.addAll((await _readLive()).where((e) => e.seq > seq));
    return result;
  }

  Future<List<HistoryEntry>> readAll() => readAfter(0);

  /// `seq` of the last entry written, 0 when there is none.
  Future<int> lastSeq() async {
    final live = await _readLive();
    if (live.isNotEmpty) return live.last.seq;
    return (await _blocks()).lastOrNull?.last ?? 0;
  }

  /// Size on disk of the whole history, in bytes.
  Future<int> sizeOnDisk() async {
    var size = await live.exists() ? await live.length() : 0;
    for (final block in await _blocks()) {
      size += await block.file.length();
    }
    return size;
  }

  Future<List<HistoryEntry>> _readLive() async {
    if (!await live.exists()) return const [];
    return _parse(await live.readAsString());
  }

  Future<List<HistoryEntry>> _readBlock(File file) async =>
      _parse(utf8.decode(gzip.decode(await file.readAsBytes())));

  Future<List<_Block>> _blocks() async {
    if (!await blocksDir.exists()) return const [];
    final blocks = <_Block>[];
    await for (final item in blocksDir.list()) {
      if (item is! File) continue;
      final match = _blockName.firstMatch(item.uri.pathSegments.last);
      if (match == null) continue;
      blocks.add(
        _Block(item, int.parse(match.group(1)!), int.parse(match.group(2)!)),
      );
    }
    blocks.sort((a, b) => a.first.compareTo(b.first));
    return blocks;
  }

  static List<HistoryEntry> _parse(String text) => [
    for (final line in const LineSplitter().convert(text))
      if (line.trim().isNotEmpty)
        HistoryEntry.fromJson(jsonDecode(line) as Json),
  ];

  static String _encode(List<HistoryEntry> entries) {
    final buffer = StringBuffer();
    for (final entry in entries) {
      buffer
        ..write(jsonEncode(entry.toJson()))
        ..write('\n');
    }
    return buffer.toString();
  }

  static String _pad(int seq) => seq.toString().padLeft(8, '0');
}

class _Block {
  _Block(this.file, this.first, this.last);

  final File file;
  final int first;
  final int last;
}
