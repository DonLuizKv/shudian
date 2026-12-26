import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shudian/core/theme/shudian_themes.dart';

void main() {
  test('the colours of each theme match the design', () {
    final neon = paletteOf(ShudianThemeId.neonPink);
    expect(neon.background, const Color(0xFF020106));
    expect(neon.ink, const Color(0xFFF2EFEA));
    expect(neon.accent, const Color(0xFFFF2E8A));

    final navy = paletteOf(ShudianThemeId.navy);
    expect(navy.background, const Color(0xFF012438));
    expect(navy.ink, const Color(0xFFDBF4FC));
    expect(navy.accent, const Color(0xFFF16F1B));

    final paper = paletteOf(ShudianThemeId.paper);
    expect(paper.background, const Color(0xFFF3F2EE));
    expect(paper.ink, const Color(0xFF0B0B0C));
    expect(paper.accent, const Color(0xFF86FF2E));
  });

  test('text on the accent uses the dark colour of the theme', () {
    expect(
      paletteOf(ShudianThemeId.neonPink).onAccent,
      const Color(0xFF020106),
    );
    expect(paletteOf(ShudianThemeId.navy).onAccent, const Color(0xFF012438));
    expect(paletteOf(ShudianThemeId.paper).onAccent, const Color(0xFF0B0B0C));
  });

  test('in Papel the green is never text', () {
    final paper = paletteOf(ShudianThemeId.paper);
    expect(paper.accentInk, paper.ink);
    final theme = buildTheme(ShudianThemeId.paper);
    expect(theme.colorScheme.tertiary, isNot(paper.accent));
    expect(theme.progressIndicatorTheme.color, paper.ink);
  });

  test('each theme uses its fonts', () {
    expect(
      buildTheme(ShudianThemeId.neonPink).textTheme.titleLarge?.fontFamily,
      'Fraunces',
    );
    expect(
      buildTheme(ShudianThemeId.navy).textTheme.bodyMedium?.fontFamily,
      'Nunito Sans',
    );
    expect(
      buildTheme(ShudianThemeId.paper).textTheme.headlineSmall?.fontFamily,
      'Space Grotesk',
    );
  });

  test('unknown theme names fall back to Neón rosa', () {
    expect(ShudianThemeId.fromName('marino?'), ShudianThemeId.neonPink);
    expect(ShudianThemeId.fromName('paper'), ShudianThemeId.paper);
  });
}
