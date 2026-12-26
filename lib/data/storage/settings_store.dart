import 'dart:convert';
import 'dart:io';

import '../model/json.dart';
import '../model/settings.dart';
import 'atomic_file.dart';

/// `settings.json`. A missing or unreadable file gives the defaults:
/// settings are not worth stopping the app for.
class SettingsStore {
  SettingsStore(Directory dir) : file = File('${dir.path}/settings.json');

  final File file;

  Future<Settings> load() async {
    await removeLeftoverTemp(file);
    try {
      if (!await file.exists()) return const Settings();
      return Settings.fromJson(jsonDecode(await file.readAsString()) as Json);
    } on FormatException {
      return const Settings();
    } on TypeError {
      return const Settings();
    }
  }

  Future<void> save(Settings settings) =>
      writeAtomic(file, utf8.encode(jsonEncode(settings.toJson())));
}
