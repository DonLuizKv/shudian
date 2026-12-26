import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import 'shudian_themes.dart';

/// The theme chosen in Ajustes.
final themeIdProvider = Provider<ShudianThemeId>(
  (ref) => ShudianThemeId.fromName(
    ref.watch(settingsProvider.select((s) => s.theme)),
  ),
);
