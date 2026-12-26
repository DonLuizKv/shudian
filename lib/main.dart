import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: file) in _fontLicenses.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/fonts/licenses/$file-OFL.txt'));
    }
  });
  runApp(
    ProviderScope(
      // Errors are shown with a manual retry instead of silent retries.
      retry: (_, _) => null,
      child: const ShudianApp(),
    ),
  );
}
