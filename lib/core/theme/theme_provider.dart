import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'shudian_themes.dart';

/// The theme chosen in Ajustes.
final themeIdProvider = NotifierProvider<ThemeIdNotifier, ShudianThemeId>(
  ThemeIdNotifier.new,
);

class ThemeIdNotifier extends Notifier<ShudianThemeId> {
  @override
  ShudianThemeId build() => ShudianThemeId.neonPink;

  void select(ShudianThemeId id) => state = id;
}
