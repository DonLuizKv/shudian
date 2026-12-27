import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../model/json.dart';
import 'atomic_file.dart';

/// Downloads the image at an address.
typedef Downloader = Future<Uint8List> Function(Uri uri);

/// Turns any image into a small WebP thumbnail.
typedef ThumbnailEncoder = Future<Uint8List> Function(Uint8List image);

/// Thumbnails of the covers: `thumbs/<sha256>.webp`, one file per image
/// (two addresses with the same picture share it), and `thumbs/index.json`
/// with the address of each and when it was last used.
///
/// Past [limitBytes] the least recently used thumbnails are deleted. The
/// cards keep the address, so a deleted thumbnail is downloaded again when
/// it is needed.
class CoverCache {
  CoverCache._(this.dir, this._download, this._encode, this._limitBytes);

  final Directory dir;
  final Downloader _download;
  final ThumbnailEncoder _encode;
  int _limitBytes;

  /// Address -> hash of its thumbnail.
  final Map<String, String> _urls = {};

  /// Hash -> size and last use.
  final Map<String, _Thumb> _files = {};
  final Map<String, Future<File?>> _inFlight = {};
  final List<Completer<void>> _waiting = [];
  int _running = 0;

  /// At most this many downloads at once.
  static const maxParallel = 4;

  /// Images larger than this are not downloaded.
  static const maxDownloadBytes = 8 * 1024 * 1024;

  File get _indexFile => File('${dir.path}/index.json');

  static Future<CoverCache> open(
    Directory dir, {
    required Downloader download,
    required ThumbnailEncoder encode,
    int limitBytes = 50 * 1024 * 1024,
  }) async {
    final cache = CoverCache._(dir, download, encode, limitBytes);
    await dir.create(recursive: true);
    await cache._load();
    return cache;
  }

  int get limitBytes => _limitBytes;

  int get sizeBytes => _files.values.fold(0, (sum, t) => sum + t.size);

  int get count => _files.length;

  /// The thumbnail of [url] if it is already here.
  File? fileFor(String url) {
    final hash = _urls[url];
    return hash == null ? null : _file(hash);
  }

  /// The thumbnail of [url], downloading it first if needed. Null when it
  /// cannot be fetched (no connection, not an image...).
  Future<File?> ensure(String url) {
    final existing = fileFor(url);
    if (existing != null) {
      _touch(_urls[url]!);
      return Future.value(existing);
    }
    // The callback must not return the removed future: whenComplete would
    // wait for it, that is, for itself.
    return _inFlight[url] ??= _fetch(url).whenComplete(() {
      _inFlight.remove(url);
    });
  }

  Future<void> setLimit(int bytes) async {
    _limitBytes = bytes;
    await _evict();
    await _save();
  }

  Future<void> clear() async {
    for (final hash in [..._files.keys]) {
      await _delete(hash);
    }
    await _save();
  }

  Future<File?> _fetch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      return null;
    }
    await _acquire();
    try {
      final image = await _download(uri);
      if (image.isEmpty || image.length > maxDownloadBytes) return null;
      final thumb = await _encode(image);
      final hash = sha256.convert(thumb).toString();
      final file = _file(hash);
      if (!_files.containsKey(hash)) {
        await writeAtomic(file, thumb);
        _files[hash] = _Thumb(thumb.length, DateTime.now().toUtc());
      }
      _urls[url] = hash;
      await _evict(keep: hash);
      await _save();
      return file;
    } catch (_) {
      return null;
    } finally {
      _release();
    }
  }

  Future<void> _acquire() async {
    if (_running < maxParallel) {
      _running++;
      return;
    }
    final turn = Completer<void>();
    _waiting.add(turn);
    await turn.future;
  }

  void _release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeAt(0).complete();
    } else {
      _running--;
    }
  }

  /// Use dates are saved at most once a day per thumbnail, so viewing
  /// covers does not keep writing to disk.
  void _touch(String hash) {
    final thumb = _files[hash];
    if (thumb == null) return;
    final now = DateTime.now().toUtc();
    if (now.difference(thumb.used).inHours < 24) return;
    thumb.used = now;
    unawaited(_save().catchError((_) {}));
  }

  Future<void> _evict({String? keep}) async {
    var size = sizeBytes;
    if (size <= _limitBytes) return;
    final oldest = _files.entries.where((e) => e.key != keep).toList()
      ..sort((a, b) => a.value.used.compareTo(b.value.used));
    for (final entry in oldest) {
      if (size <= _limitBytes) break;
      size -= entry.value.size;
      await _delete(entry.key);
    }
  }

  Future<void> _delete(String hash) async {
    _files.remove(hash);
    _urls.removeWhere((_, h) => h == hash);
    final file = _file(hash);
    if (await file.exists()) await file.delete();
  }

  File _file(String hash) => File('${dir.path}/$hash.webp');

  Future<void> _load() async {
    await removeLeftoverTemp(_indexFile);
    if (!await _indexFile.exists()) return;
    try {
      final json = jsonDecode(await _indexFile.readAsString()) as Json;
      for (final MapEntry(:key, :value) in (json['files'] as Json).entries) {
        final item = value as Json;
        if (!await _file(key).exists()) continue;
        _files[key] = _Thumb(item['size'] as int, decodeDate(item['used']));
      }
      for (final MapEntry(:key, :value) in (json['urls'] as Json).entries) {
        if (_files.containsKey(value)) _urls[key] = value as String;
      }
    } catch (_) {
      // A damaged index only costs downloading the covers again.
      _files.clear();
      _urls.clear();
    }
  }

  Future<void> _save() => writeAtomic(
    _indexFile,
    utf8.encode(
      jsonEncode({
        'schema': 1,
        'urls': _urls,
        'files': {
          for (final MapEntry(:key, :value) in _files.entries)
            key: {'size': value.size, 'used': encodeDate(value.used)},
        },
      }),
    ),
  );
}

class _Thumb {
  _Thumb(this.size, this.used);

  final int size;
  DateTime used;
}
