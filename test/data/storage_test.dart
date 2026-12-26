import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/model/enums.dart';
import 'package:shudian/data/model/history_entry.dart';
import 'package:shudian/data/model/library.dart';
import 'package:shudian/data/model/settings.dart';
import 'package:shudian/data/model/work.dart';
import 'package:shudian/data/storage/atomic_file.dart';
import 'package:shudian/data/storage/history_log.dart';
import 'package:shudian/data/storage/library_store.dart';
import 'package:shudian/data/storage/migrations.dart';
import 'package:shudian/data/storage/settings_store.dart';

final _date = DateTime.utc(2026, 12, 28, 10);

Work _work(String id, {String title = 'Frieren'}) => Work(
  id: id,
  kind: WorkKind.anime,
  title: title,
  createdAt: _date,
  updatedAt: _date,
);

HistoryEntry _entry(int seq, {String work = 'w1'}) => HistoryEntry(
  seq: seq,
  at: _date,
  op: HistoryOp.set,
  work: work,
  field: 'title',
  oldValue: 'a$seq',
  newValue: 'b$seq',
);

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shudian_storage_');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  group('writeAtomic', () {
    test('replaces the file and leaves no temporary file', () async {
      final file = File('${dir.path}/a.bin');
      await writeAtomic(file, [1, 2, 3]);
      await writeAtomic(file, [4, 5]);
      expect(await file.readAsBytes(), [4, 5]);
      expect(File('${file.path}.tmp').existsSync(), isFalse);
    });

    test('an interrupted write keeps the previous file', () async {
      final file = File('${dir.path}/a.bin');
      await writeAtomic(file, [1, 2, 3]);
      // A crash before the rename leaves only the temporary file.
      await File('${file.path}.tmp').writeAsBytes([9]);
      expect(await file.readAsBytes(), [1, 2, 3]);
      await removeLeftoverTemp(file);
      expect(File('${file.path}.tmp').existsSync(), isFalse);
    });
  });

  group('LibraryStore', () {
    test('a missing file is an empty library', () async {
      final library = await LibraryStore(dir).load();
      expect(library.works, isEmpty);
      expect(library.seq, 0);
    });

    test(
      'saves gzip-compressed JSON with the schema and reads it back',
      () async {
        final store = LibraryStore(dir);
        await store.save(
          Library(seq: 7, works: {'w1': _work('w1'), 'w2': _work('w2')}),
        );
        final raw = jsonDecode(
          utf8.decode(gzip.decode(await store.file.readAsBytes())),
        );
        expect(raw['schema'], Library.schema);
        expect(raw['seq'], 7);

        final loaded = await store.load();
        expect(loaded.seq, 7);
        expect(loaded.works.keys, ['w1', 'w2']);
        expect(loaded.works['w1']!.title, 'Frieren');
      },
    );

    test('a damaged file is reported and left untouched', () async {
      final store = LibraryStore(dir);
      await store.file.writeAsBytes([1, 2, 3, 4]);
      await expectLater(store.load(), throwsA(isA<CorruptLibraryException>()));
      expect(await store.file.readAsBytes(), [1, 2, 3, 4]);
    });

    test('data from a newer schema is refused', () async {
      final store = LibraryStore(dir);
      final json = {'schema': Library.schema + 1, 'seq': 0, 'works': []};
      await store.file.writeAsBytes(gzip.encode(utf8.encode(jsonEncode(json))));
      await expectLater(store.load(), throwsA(isA<NewerSchemaException>()));
    });

    test('a file without schema is read as schema 1', () {
      expect(migrateLibrary({'works': []})['works'], isEmpty);
    });
  });

  group('HistoryLog', () {
    test('appends one change per line and reads them in order', () async {
      final log = HistoryLog(dir);
      await log.append([_entry(1), _entry(2)]);
      await log.append([_entry(3)]);
      final lines = await log.live.readAsLines();
      expect(lines, hasLength(3));
      expect(jsonDecode(lines.first)['old'], 'a1');
      expect((await log.readAll()).map((e) => e.seq), [1, 2, 3]);
      expect((await log.readAfter(1)).map((e) => e.seq), [2, 3]);
      expect(await log.lastSeq(), 3);
    });

    test('compresses into blocks past the size limit', () async {
      final log = HistoryLog(dir, rotateAtBytes: 400);
      for (var seq = 1; seq <= 20; seq++) {
        await log.append([_entry(seq)]);
      }
      final blocks = log.blocksDir.listSync().whereType<File>().toList();
      expect(blocks, isNotEmpty);
      expect(blocks.every((f) => f.path.endsWith('.jsonl.gz')), isTrue);
      expect((await log.readAll()).map((e) => e.seq), [
        for (var i = 1; i <= 20; i++) i,
      ]);
      expect((await log.readAfter(15)).map((e) => e.seq), [16, 17, 18, 19, 20]);
      expect(await log.lastSeq(), 20);
    });

    test('drops a last line left half written', () async {
      final log = HistoryLog(dir);
      await log.append([_entry(1), _entry(2)]);
      await log.live.writeAsString(
        '{"seq":3,"at":"2026',
        mode: FileMode.append,
      );
      await log.repair();
      expect((await log.readAll()).map((e) => e.seq), [1, 2]);
      await log.append([_entry(3)]);
      expect((await log.readAll()).map((e) => e.seq), [1, 2, 3]);
    });

    test('drops the lines a rotation already copied into a block', () async {
      final log = HistoryLog(dir);
      await log.append([_entry(1), _entry(2)]);
      final copy = await log.live.readAsBytes();
      await log.rotate();
      // A crash after writing the block but before emptying the file.
      await log.live.writeAsBytes(copy);
      await log.append([_entry(3)]);
      await log.repair();
      expect((await log.readAll()).map((e) => e.seq), [1, 2, 3]);
    });
  });

  group('SettingsStore', () {
    test('saves and reads the settings', () async {
      final store = SettingsStore(dir);
      await store.save(const Settings(theme: 'paper', animations: false));
      final loaded = await store.load();
      expect(loaded.theme, 'paper');
      expect(loaded.animations, isFalse);
      expect(loaded.coverCacheMb, 50);
    });

    test('an unreadable file gives the defaults', () async {
      final store = SettingsStore(dir);
      await store.file.writeAsString('{not json');
      expect((await store.load()).theme, 'neonPink');
      await store.file.writeAsString('{"animations": "yes"}');
      expect((await store.load()).animations, isTrue);
    });
  });
}
