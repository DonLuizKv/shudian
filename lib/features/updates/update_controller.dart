import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import 'update_platform.dart';
import 'update_release.dart';

enum UpdateStatus {
  /// Not checked yet.
  idle,
  checking,

  /// The installed version is the latest.
  upToDate,

  /// [UpdateState.release] is newer than the installed version.
  available,
  downloading,

  /// The APK is downloaded and verified ([UpdateState.apkPath]).
  ready,

  /// The last step failed ([UpdateState.error]).
  failed,
}

class UpdateState {
  const UpdateState({
    this.status = UpdateStatus.idle,
    this.release,
    this.received = 0,
    this.apkPath,
    this.error,
    this.dismissed = false,
  });

  final UpdateStatus status;
  final UpdateRelease? release;

  /// Bytes of the APK downloaded so far.
  final int received;
  final String? apkPath;

  /// User-facing Spanish message of the last failure.
  final String? error;

  /// The user closed the update notice ("Más tarde") until the next launch
  /// or manual check.
  final bool dismissed;

  /// 0..1 while downloading.
  double get progress {
    final size = release?.size ?? 0;
    if (size <= 0) return 0;
    return (received / size).clamp(0, 1).toDouble();
  }

  /// There is a newer version to offer (whatever step it is at).
  bool get hasUpdate => release != null && status != UpdateStatus.upToDate;

  UpdateState copyWith({
    UpdateStatus? status,
    UpdateRelease? release,
    int? received,
    String? apkPath,
    String? error,
    bool? dismissed,
  }) => UpdateState(
    status: status ?? this.status,
    release: release ?? this.release,
    received: received ?? this.received,
    apkPath: apkPath ?? this.apkPath,
    error: error,
    dismissed: dismissed ?? this.dismissed,
  );
}

/// Checks `latest.json` of the latest GitHub release, downloads the APK
/// into the app's cache, verifies its SHA-256 and hands it to the system
/// installer. Nothing runs in the background: the app checks when it starts
/// and when the user asks (Ajustes → Actualizaciones). No notifications.
class UpdateController extends Notifier<UpdateState> {
  static const checkFailedMessage =
      'No se pudo buscar actualizaciones. Revisa tu conexión.';
  static const downloadFailedMessage =
      'No se pudo descargar la actualización. Intenta de nuevo.';
  static const corruptMessage =
      'La descarga llegó dañada. Vuelve a intentarlo.';
  static const permissionMessage =
      'Permite que Shudian instale apps y vuelve a tocar Instalar.';
  static const installFailedMessage = 'No se pudo abrir el instalador.';

  static const _timeout = Duration(seconds: 20);
  static const _maxRedirects = 5;
  static const _redirectStatus = {301, 302, 303, 307, 308};

  @override
  UpdateState build() => const UpdateState();

  UpdatePlatform get _platform => ref.read(updatePlatformProvider);
  http.Client get _client => ref.read(updateHttpClientProvider);

  bool get isSupported => _platform.isSupported;

  bool get _busy =>
      state.status == UpdateStatus.checking ||
      state.status == UpdateStatus.downloading;

  /// The check when the app starts: silent when it fails or there is
  /// nothing new.
  Future<void> checkOnLaunch() async {
    if (!isSupported || state.status != UpdateStatus.idle) return;
    await check();
  }

  /// Reads the manifest. [manual] checks show their failures and bring a
  /// dismissed notice back.
  Future<void> check({bool manual = false}) async {
    if (!isSupported || _busy) return;
    if (state.status == UpdateStatus.ready && !manual) return;
    final previous = state;
    state = UpdateState(
      status: UpdateStatus.checking,
      dismissed: !manual && previous.dismissed,
    );
    final UpdateRelease? release;
    try {
      release = await _fetchManifest();
    } catch (_) {
      state = UpdateState(
        status: manual ? UpdateStatus.failed : UpdateStatus.idle,
        error: manual ? checkFailedMessage : null,
      );
      return;
    }
    final newer =
        release != null &&
        (compareVersions(release.version, appVersion) ?? 0) > 0;
    if (!newer) {
      state = const UpdateState(status: UpdateStatus.upToDate);
      return;
    }
    // Keep a download already verified for the same version.
    final kept =
        previous.status == UpdateStatus.ready &&
        previous.release?.version == release.version;
    state = UpdateState(
      status: kept ? UpdateStatus.ready : UpdateStatus.available,
      release: release,
      apkPath: kept ? previous.apkPath : null,
      dismissed: !manual && previous.dismissed,
    );
  }

  /// Hides the notice until the next launch or manual check.
  void dismiss() => state = state.copyWith(dismissed: true, error: state.error);

  /// Downloads and verifies the APK of the offered release.
  Future<void> download() async {
    final release = state.release;
    if (release == null || _busy) return;
    state = UpdateState(
      status: UpdateStatus.downloading,
      release: release,
      dismissed: state.dismissed,
    );
    try {
      final dir = Directory(await _platform.updatesDir());
      await dir.create(recursive: true);
      final file = File(
        '${dir.path}${Platform.pathSeparator}${release.fileName}',
      );
      if (!await _verified(file, release)) {
        await _clean(dir);
        await _downloadTo(file, release);
        if (!await _verified(file, release)) {
          await _delete(file);
          _fail(release, corruptMessage);
          return;
        }
      }
      state = UpdateState(
        status: UpdateStatus.ready,
        release: release,
        received: release.size,
        apkPath: file.path,
        dismissed: state.dismissed,
      );
    } catch (_) {
      _fail(release, downloadFailedMessage);
    }
  }

  /// Opens the system installer, or Shudian's "Install unknown apps" setting
  /// the first time.
  Future<void> install() async {
    final path = state.apkPath;
    final release = state.release;
    if (state.status != UpdateStatus.ready || path == null) return;
    try {
      if (!await _platform.canInstall()) {
        await _platform.openInstallSettings();
        state = state.copyWith(error: permissionMessage);
        return;
      }
      await _platform.install(path);
      // The installer is open: clear an earlier permission message.
      state = state.copyWith();
    } catch (_) {
      state = UpdateState(
        status: UpdateStatus.ready,
        release: release,
        apkPath: path,
        received: release?.size ?? 0,
        error: installFailedMessage,
      );
    }
  }

  void _fail(UpdateRelease release, String message) {
    state = UpdateState(
      status: UpdateStatus.failed,
      release: release,
      error: message,
      dismissed: state.dismissed,
    );
  }

  /// The release of `latest.json`, or null when the latest release has none
  /// (releases older than the updater) or it is not valid.
  Future<UpdateRelease?> _fetchManifest() async {
    final response = await _get(latestManifestUrl);
    final status = response.statusCode;
    if (status == 404) {
      await response.stream.drain<void>();
      return null;
    }
    if (status != 200) {
      await response.stream.drain<void>();
      throw HttpException('HTTP $status');
    }
    final body = utf8.decode(
      await response.stream.toBytes().timeout(_timeout),
      allowMalformed: true,
    );
    try {
      return UpdateRelease.fromJson(jsonDecode(body));
    } on FormatException {
      return null;
    }
  }

  /// GET following redirects by hand, each hop checked against
  /// [isAllowedUpdateUrl].
  Future<http.StreamedResponse> _get(Uri url) async {
    var current = url;
    for (var hop = 0; ; hop++) {
      if (!isAllowedUpdateUrl(current)) {
        throw HttpException('Host no permitido: ${current.host}');
      }
      final request = http.Request('GET', current)..followRedirects = false;
      final response = await _client.send(request).timeout(_timeout);
      if (_redirectStatus.contains(response.statusCode)) {
        await response.stream.drain<void>();
        final location = response.headers['location'];
        if (location == null || hop >= _maxRedirects) {
          throw const HttpException('Redirección no válida');
        }
        current = current.resolve(location);
        continue;
      }
      return response;
    }
  }

  Future<void> _downloadTo(File file, UpdateRelease release) async {
    final response = await _get(release.apkUrl);
    if (response.statusCode != 200) {
      await response.stream.drain<void>();
      throw HttpException('HTTP ${response.statusCode}');
    }
    final sink = file.openWrite();
    var received = 0;
    var reported = 0;
    try {
      await for (final chunk in response.stream.timeout(_timeout)) {
        received += chunk.length;
        if (received > release.size) {
          throw const HttpException('El APK es más grande de lo anunciado');
        }
        sink.add(chunk);
        // About 100 updates for the whole download.
        if (received - reported >= release.size ~/ 100) {
          reported = received;
          state = state.copyWith(received: received);
        }
      }
    } finally {
      await sink.close();
    }
    state = state.copyWith(received: received);
  }

  Future<bool> _verified(File file, UpdateRelease release) async {
    if (!await file.exists() || await file.length() != release.size) {
      return false;
    }
    return (await _platform.sha256(file.path)).toLowerCase() == release.sha256;
  }

  /// Removes older downloads.
  static Future<void> _clean(Directory dir) async {
    await for (final entry in dir.list()) {
      if (entry is File) await _delete(entry);
    }
  }

  static Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}

/// Plain HTTP client of the updater (a provider so tests can replace it).
final updateHttpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final updateProvider = NotifierProvider<UpdateController, UpdateState>(
  UpdateController.new,
);
