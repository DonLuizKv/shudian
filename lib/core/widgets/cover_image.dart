import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../data/storage/cover_cache.dart';
import '../providers.dart';

/// The cover thumbnails, opened once with the limit set in Ajustes.
final coverCacheProvider = FutureProvider<CoverCache>((ref) async {
  final dir = ref.watch(dataDirProvider);
  final limitMb = ref.read(settingsProvider).coverCacheMb;
  final cache = await CoverCache.open(
    Directory('${dir.path}/thumbs'),
    download: _download,
    encode: _encodeWebp,
    limitBytes: limitMb * 1024 * 1024,
  );
  ref.listen(
    settingsProvider.select((s) => s.coverCacheMb),
    (_, mb) => cache.setLimit(mb * 1024 * 1024),
  );
  return cache;
});

Future<Uint8List> _download(Uri uri) async {
  final response = await http.get(uri).timeout(const Duration(seconds: 20));
  final type = response.headers['content-type'] ?? '';
  if (response.statusCode != 200 || !type.startsWith('image/')) {
    throw HttpException('Sin imagen (${response.statusCode})', uri: uri);
  }
  return response.bodyBytes;
}

/// About 240 x 360 px at 75 % quality: 10 to 20 KB per cover.
Future<Uint8List> _encodeWebp(Uint8List image) =>
    FlutterImageCompress.compressWithList(
      image,
      minWidth: 240,
      minHeight: 360,
      quality: 75,
      format: CompressFormat.webp,
    );

/// The thumbnail file of a cover address, downloaded when missing.
final coverFileProvider = FutureProvider.autoDispose.family<File?, String>((
  ref,
  url,
) async {
  final cache = await ref.watch(coverCacheProvider.future);
  return cache.ensure(url);
});

/// The image of a cover for [BookCover], or null to compose one.
final coverImageProvider = Provider.autoDispose.family<ImageProvider?, String?>(
  (ref, url) {
    if (url == null) return null;
    final file = ref.watch(coverFileProvider(url)).value;
    return file == null ? null : FileImage(file);
  },
);
