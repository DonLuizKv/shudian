import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the updater needs from the phone (MainActivity.kt).
abstract class UpdatePlatform {
  /// Updates work here (Android only).
  bool get isSupported;

  /// Private cache folder the APK is downloaded to.
  Future<String> updatesDir();

  /// Lowercase hex SHA-256 of the file at [path].
  Future<String> sha256(String path);

  /// Shudian may open the package installer (Android 8+ asks once).
  Future<bool> canInstall();

  /// Opens the "Install unknown apps" setting of Shudian.
  Future<void> openInstallSettings();

  /// Hands the APK at [path] to the system installer.
  Future<void> install(String path);
}

class MethodChannelUpdatePlatform implements UpdatePlatform {
  const MethodChannelUpdatePlatform();

  static const _channel = MethodChannel('shudian/updates');

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<String> updatesDir() async =>
      (await _channel.invokeMethod<String>('updatesDir'))!;

  @override
  Future<String> sha256(String path) async =>
      (await _channel.invokeMethod<String>('sha256', {'path': path}))!;

  @override
  Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  @override
  Future<void> openInstallSettings() =>
      _channel.invokeMethod<void>('openInstallSettings');

  @override
  Future<void> install(String path) =>
      _channel.invokeMethod<void>('install', {'path': path});
}

final updatePlatformProvider = Provider<UpdatePlatform>(
  (ref) => const MethodChannelUpdatePlatform(),
);
