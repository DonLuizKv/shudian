import 'package:material_ui/material_ui.dart';

/// The themes of Shudian. Colours and fonts live only here.
///
/// Each theme follows 60/30/10: [ShudianPalette.background] fills the
/// screen, [ShudianPalette.ink] is the text and the pages of the books,
/// and [ShudianPalette.accent] marks the few important things.
enum ShudianThemeId {
  neonPink('Neón rosa'),
  navy('Marino'),
  paper('Papel');

  const ShudianThemeId(this.label);

  /// Name shown in Ajustes.
  final String label;

  static ShudianThemeId fromName(String? name) => values.firstWhere(
    (id) => id.name == name,
    orElse: () => ShudianThemeId.neonPink,
  );
}

/// Colours and fonts of one theme.
@immutable
class ShudianPalette {
  const ShudianPalette({
    required this.id,
    required this.brightness,
    required this.background,
    required this.ink,
    required this.accent,
    required this.accentIsInk,
    required this.headingFont,
    required this.bodyFont,
  });

  final ShudianThemeId id;
  final Brightness brightness;

  /// Main colour (60 %): the background.
  final Color background;

  /// Secondary colour (30 %): text, book pages and surfaces.
  final Color ink;

  /// Accent (10 %).
  final Color accent;

  /// Whether [accent] can be used for text and thin icons. In "Papel" the
  /// green does not read on the light background, so it is only a fill.
  final bool accentIsInk;

  final String headingFont;
  final String bodyFont;

  /// Text and icons drawn on top of [accent]: the dark colour of the theme.
  Color get onAccent => brightness == Brightness.dark ? background : ink;

  /// Colour for accent text, links and thin icons.
  Color get accentInk => accentIsInk ? accent : ink;

  /// A book page: the secondary colour, with the main colour as its text.
  Color get page => ink;
  Color get onPage => background;

  /// Surfaces a little apart from the background (cards, fields, sheets).
  Color surface(double level) => Color.lerp(background, ink, level)!;

  /// The palette inside a book page: the secondary colour is the paper and
  /// the main one the text. There the accent is only a fill, never text:
  /// on the page none of the accents has enough contrast for small text.
  ShudianPalette forPage() => ShudianPalette(
    id: id,
    brightness: brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark,
    background: ink,
    ink: background,
    accent: accent,
    accentIsInk: false,
    headingFont: headingFont,
    bodyFont: bodyFont,
  );
}

const _palettes = {
  ShudianThemeId.neonPink: ShudianPalette(
    id: ShudianThemeId.neonPink,
    brightness: Brightness.dark,
    background: Color(0xFF020106),
    ink: Color(0xFFF2EFEA),
    accent: Color(0xFFFF2E8A),
    accentIsInk: true,
    headingFont: 'Fraunces',
    bodyFont: 'DM Sans',
  ),
  ShudianThemeId.navy: ShudianPalette(
    id: ShudianThemeId.navy,
    brightness: Brightness.dark,
    background: Color(0xFF012438),
    ink: Color(0xFFDBF4FC),
    accent: Color(0xFFF16F1B),
    accentIsInk: true,
    headingFont: 'Lora',
    bodyFont: 'Nunito Sans',
  ),
  ShudianThemeId.paper: ShudianPalette(
    id: ShudianThemeId.paper,
    brightness: Brightness.light,
    background: Color(0xFFF3F2EE),
    ink: Color(0xFF0B0B0C),
    accent: Color(0xFF86FF2E),
    accentIsInk: false,
    headingFont: 'Space Grotesk',
    bodyFont: 'IBM Plex Sans',
  ),
};

/// Font family of the splash characters 书店 (a subset of Noto Serif SC).
const splashFont = 'Noto Serif SC Splash';

ShudianPalette paletteOf(ShudianThemeId id) => _palettes[id]!;

/// The palette of the current theme, from the [ThemeData] built below.
extension ShudianThemeContext on BuildContext {
  ShudianPalette get palette =>
      Theme.of(this).extension<ShudianPaletteExtension>()!.palette;
}

/// Carries the [ShudianPalette] inside [ThemeData].
class ShudianPaletteExtension extends ThemeExtension<ShudianPaletteExtension> {
  const ShudianPaletteExtension(this.palette);

  final ShudianPalette palette;

  @override
  ShudianPaletteExtension copyWith({ShudianPalette? palette}) =>
      ShudianPaletteExtension(palette ?? this.palette);

  @override
  ShudianPaletteExtension lerp(ShudianPaletteExtension? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// Minimum size of anything that can be tapped.
const double minTapTarget = 48;

ThemeData buildTheme(ShudianThemeId id) => buildThemeFrom(paletteOf(id));

/// Theme for what is drawn on a book page.
ThemeData buildPageTheme(ShudianThemeId id) =>
    buildThemeFrom(paletteOf(id).forPage());

ThemeData buildThemeFrom(ShudianPalette p) {
  final scheme = ColorScheme(
    brightness: p.brightness,
    primary: p.accent,
    onPrimary: p.onAccent,
    secondary: p.ink,
    onSecondary: p.background,
    tertiary: p.accentInk,
    onTertiary: p.background,
    error: p.brightness == Brightness.dark
        ? const Color(0xFFFF8A80)
        : const Color(0xFFB3261E),
    onError: p.brightness == Brightness.dark
        ? const Color(0xFF020106)
        : const Color(0xFFFFFFFF),
    surface: p.background,
    onSurface: p.ink,
    onSurfaceVariant: p.ink.withValues(alpha: 0.72),
    surfaceContainerLowest: p.surface(0.02),
    surfaceContainerLow: p.surface(0.04),
    surfaceContainer: p.surface(0.06),
    surfaceContainerHigh: p.surface(0.09),
    surfaceContainerHighest: p.surface(0.12),
    outline: p.ink.withValues(alpha: 0.36),
    outlineVariant: p.ink.withValues(alpha: 0.16),
    inverseSurface: p.ink,
    onInverseSurface: p.background,
    inversePrimary: p.accent,
    shadow: const Color(0xFF000000),
    scrim: const Color(0xFF000000),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: p.bodyFont,
    scaffoldBackgroundColor: p.background,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
  );

  TextStyle? heading(TextStyle? style) =>
      style?.copyWith(fontFamily: p.headingFont, fontWeight: FontWeight.w600);

  final text = base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink);

  return base.copyWith(
    extensions: [ShudianPaletteExtension(p)],
    textTheme: text.copyWith(
      displayLarge: heading(text.displayLarge),
      displayMedium: heading(text.displayMedium),
      displaySmall: heading(text.displaySmall),
      headlineLarge: heading(text.headlineLarge),
      headlineMedium: heading(text.headlineMedium),
      headlineSmall: heading(text.headlineSmall),
      titleLarge: heading(text.titleLarge),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.background,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: heading(text.titleLarge),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size.square(minTapTarget)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        minimumSize: const Size(64, minTapTarget),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.ink,
        minimumSize: const Size(64, minTapTarget),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accentInk,
        minimumSize: const Size(64, minTapTarget),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: p.onAccent,
    ),
    chipTheme: base.chipTheme.copyWith(
      selectedColor: p.accent,
      checkmarkColor: p.onAccent,
      secondaryLabelStyle: TextStyle(color: p.onAccent),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface(0.06),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.accentInk, width: 1.5),
      ),
    ),
    // Thin lines use accentInk: in "Papel" the green is only a fill.
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accentInk),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accentInk,
      thumbColor: p.accent,
      inactiveTrackColor: p.ink.withValues(alpha: 0.2),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.onAccent : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? p.accent : null,
      ),
    ),
  );
}
