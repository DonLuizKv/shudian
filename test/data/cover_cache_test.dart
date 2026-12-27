import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shudian/data/storage/cover_cache.dart';

void main() {
  late Directory dir;
  late List<Uri> downloads;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('shudian_covers_');
    downloads = [];
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  /// The "image" of an address is its path repeated; the "thumbnail"
  /// keeps the first 1000 bytes.
  Future<CoverCache> open({int limit = 1 << 20, bool fail = false}) =>
      CoverCache.open(
        dir,
        limitBytes: limit,
        download: (uri) async {
          downloads.add(uri);
          if (fail) throw const SocketException('sin conexión');
          return Uint8List.fromList(
            List.generate(
              4000,
              (i) => uri.path.codeUnitAt(i % uri.path.length),
            ),
          );
        },
        encode: (image) async => Uint8List.fromList(image.take(1000).toList()),
      );

  test('downloads once and keeps a WebP named by its content', () async {
    final cache = await open();
    final file = await cache.ensure('https://example.com/a.jpg');
    expect(file, isNotNull);
    expect(file!.path, endsWith('.webp'));
    expect(await file.length(), 1000);
    await cache.ensure('https://example.com/a.jpg');
    expect(downloads, hasLength(1));
    expect(cache.fileFor('https://example.com/a.jpg')!.path, file.path);
  });

  test('two addresses with the same picture share one file', () async {
    final cache = await open();
    final a = await cache.ensure('https://one.example/a.jpg');
    final b = await cache.ensure('https://two.example/a.jpg');
    expect(a!.path, b!.path);
    expect(cache.count, 1);
  });

  test('the index survives reopening', () async {
    await (await open()).ensure('https://example.com/a.jpg');
    final again = await open();
    expect(again.fileFor('https://example.com/a.jpg'), isNotNull);
    expect(again.sizeBytes, 1000);
  });

  test('past the limit the least recently used thumbnails go', () async {
    final cache = await open(limit: 2500);
    await cache.ensure('https://example.com/a.jpg');
    await cache.ensure('https://example.com/bb.jpg');
    await cache.ensure('https://example.com/ccc.jpg');
    expect(cache.count, 2);
    expect(cache.sizeBytes, lessThanOrEqualTo(2500));
    expect(cache.fileFor('https://example.com/a.jpg'), isNull);
    expect(cache.fileFor('https://example.com/ccc.jpg'), isNotNull);

    await cache.setLimit(1000);
    expect(cache.count, 1);
    await cache.clear();
    expect(cache.count, 0);
    expect(
      dir.listSync().whereType<File>().where((f) => f.path.endsWith('.webp')),
      isEmpty,
    );
  });

  test(
    'without connection or with a bad address there is no thumbnail',
    () async {
      final offline = await open(fail: true);
      expect(await offline.ensure('https://example.com/a.jpg'), isNull);
      expect(await offline.ensure('ftp://example.com/a.jpg'), isNull);
      expect(await offline.ensure('no es una dirección'), isNull);
    },
  );

  test('a damaged index only means downloading again', () async {
    await (await open()).ensure('https://example.com/a.jpg');
    await File('${dir.path}/index.json').writeAsString('{roto');
    final again = await open();
    expect(again.fileFor('https://example.com/a.jpg'), isNull);
    expect(await again.ensure('https://example.com/a.jpg'), isNotNull);
  });
}
