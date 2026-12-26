import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/providers.dart';
import 'data/storage/settings_store.dart';

/// Bundled fonts and the names shown in the licenses page.
const _fontLicenses = {
  'Fraunces': 'fraunces',
  'DM Sans': 'dmsans',
  'Lora': 'lora',
  'Nunito Sans': 'nunitosans',
  'Space Grotesk': 'spacegrotesk',
  'IBM Plex Sans': 'ibmplexsans',
  'Noto Serif SC': 'notoserifsc',
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: file) in _fontLicenses.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/fonts/licenses/$file-OFL.txt'));
    }
  });
  final support = await getApplicationSupportDirectory();
  final dataDir = Directory('${support.path}/library');
  await dataDir.create(recursive: true);
  final settings = await SettingsStore(dataDir).load();
  runApp(
    ProviderScope(
      // Errors are shown with a manual retry instead of silent retries.
      retry: (_, _) => null,
      overrides: [
        dataDirProvider.overrideWithValue(dataDir),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const ShudianApp(),
    ),
  );
}
