import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shudian/core/config/app_config.dart';
import 'package:shudian/features/updates/update_controller.dart';
import 'package:shudian/features/updates/update_platform.dart';
import 'package:shudian/features/updates/update_release.dart';

class _FakePlatform implements UpdatePlatform {
  _FakePlatform(this.dir);

  final Directory dir;
  bool allowed = true;
  final installed = <String>[];

  @override
  bool get isSupported => true;

  @override
  Future<String> updatesDir() async => dir.path;

  @override
  Future<String> sha256(String path) async =>
      sha256Of(await File(path).readAsBytes());

  @override
  Future<bool> canInstall() async => allowed;

  @override
  Future<void> openInstallSettings() async {}

  @override
  Future<void> install(String path) async => installed.add(path);
}

String sha256Of(List<int> bytes) => sha256.convert(bytes).toString();

final _apk = List<int>.generate(5000, (i) => i % 251);
final _apkUrl =
    'https://github.com/$updatesRepo/releases/download/v9.0.0/shudian-v9.0.0.apk';

Map<String, Object?> _manifest({
  String version = '9.0.0',
  String? url,
  String? sha,
  int? size,
}) => {
  'version': version,
  'notes': '### Añadido\n\n- Algo nuevo.',
  'pubDate': '2027-01-01T00:00:00Z',
  'apk': {
    'name': 'shudian-v$version.apk',
    'url': url ?? _apkUrl,
    'sha256': sha ?? sha256Of(_apk),
    'size': size ?? _apk.length,
  },
};

void main() {
  group('UpdateRelease', () {
    test('reads a valid manifest', () {
      final r = UpdateRelease.fromJson(_manifest())!;
      expect(r.version, '9.0.0');
      expect(r.fileName, 'shudian-v9.0.0.apk');
      expect(parseNotes(r.notes).map((b) => b.text), [
        'Añadido',
        'Algo nuevo.',
      ]);
    });

    test('refuses APKs from elsewhere and broken fields', () {
      expect(
        UpdateRelease.fromJson(_manifest(url: 'https://evil.example/a.apk')),
        isNull,
      );
      expect(
        UpdateRelease.fromJson(
          _manifest(
            url: 'https://github.com/otro/repo/releases/download/v9/a.apk',
          ),
        ),
        isNull,
      );
      expect(UpdateRelease.fromJson(_manifest(sha: 'abc')), isNull);
      expect(UpdateRelease.fromJson(_manifest(size: 0)), isNull);
      expect(UpdateRelease.fromJson(_manifest(version: '9.0')), isNull);
      expect(UpdateRelease.fromJson('nada'), isNull);
    });

    test('versions compare by number', () {
      expect(compareVersions('1.10.0', '1.9.9'), greaterThan(0));
      expect(compareVersions('1.0.0', '1.0.0'), 0);
      expect(compareVersions('1.0', '1.0.0'), isNull);
    });
  });

  group('UpdateController', () {
    late Directory dir;
    late _FakePlatform platform;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('shudian_updates_');
      platform = _FakePlatform(dir);
    });

    tearDown(() async {
      await dir.delete(recursive: true);
    });

    ProviderContainer container(
      Future<http.Response> Function(http.Request) handler,
    ) {
      final c = ProviderContainer(
        overrides: [
          updatePlatformProvider.overrideWithValue(platform),
          updateHttpClientProvider.overrideWithValue(MockClient(handler)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    /// GitHub: the manifest redirects to the asset host, the APK too.
    Future<http.Response> github(
      http.Request r, {
      Map<String, Object?>? manifest,
      List<int>? apk,
    }) async {
      final url = r.url.toString();
      if (url == latestManifestUrl.toString()) {
        return http.Response(
          '',
          302,
          headers: {
            'location':
                'https://release-assets.githubusercontent.com/latest.json',
          },
        );
      }
      if (url.endsWith('/latest.json')) {
        return http.Response.bytes(
          utf8.encode(jsonEncode(manifest ?? _manifest())),
          200,
        );
      }
      if (url == _apkUrl) {
        return http.Response(
          '',
          302,
          headers: {
            'location': 'https://release-assets.githubusercontent.com/apk',
          },
        );
      }
      if (url.endsWith('/apk')) return http.Response.bytes(apk ?? _apk, 200);
      return http.Response('no', 404);
    }

    test('finds, downloads, verifies and installs a newer version', () async {
      final c = container(github);
      final updates = c.read(updateProvider.notifier);
      await updates.check(manual: true);
      expect(c.read(updateProvider).status, UpdateStatus.available);

      await updates.download();
      final state = c.read(updateProvider);
      expect(state.status, UpdateStatus.ready);
      expect(File(state.apkPath!).lengthSync(), _apk.length);

      await updates.install();
      expect(platform.installed, [state.apkPath]);
    });

    test('the same version is up to date', () async {
      final c = container(
        (r) => github(r, manifest: _manifest(version: appVersion)),
      );
      await c.read(updateProvider.notifier).check(manual: true);
      expect(c.read(updateProvider).status, UpdateStatus.upToDate);
    });

    test('a damaged download is refused and deleted', () async {
      final c = container((r) => github(r, apk: [..._apk.take(4999), 0]));
      final updates = c.read(updateProvider.notifier);
      await updates.check(manual: true);
      await updates.download();
      final state = c.read(updateProvider);
      expect(state.status, UpdateStatus.failed);
      expect(state.error, UpdateController.corruptMessage);
      expect(dir.listSync(), isEmpty);
    });

    test('redirects to other hosts are not followed', () async {
      final c = container((r) async {
        if (r.url == latestManifestUrl) {
          return http.Response(
            '',
            302,
            headers: {'location': 'https://evil.example/x'},
          );
        }
        return http.Response('no', 404);
      });
      await c.read(updateProvider.notifier).check(manual: true);
      expect(c.read(updateProvider).status, UpdateStatus.failed);
    });

    test('a failed check on launch stays silent', () async {
      final c = container((_) async => throw const SocketException('sin red'));
      await c.read(updateProvider.notifier).checkOnLaunch();
      expect(c.read(updateProvider).status, UpdateStatus.idle);
      expect(c.read(updateProvider).error, isNull);
    });

    test('without permission it opens the setting and explains', () async {
      platform.allowed = false;
      final c = container(github);
      final updates = c.read(updateProvider.notifier);
      await updates.check(manual: true);
      await updates.download();
      await updates.install();
      expect(platform.installed, isEmpty);
      expect(c.read(updateProvider).error, UpdateController.permissionMessage);
    });
  });
}
