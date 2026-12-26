import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/model/enums.dart';
import '../../data/model/work.dart';
import 'shudian_themes.dart';

/// How a book spine looks: generated from the work, no images.
@immutable
class SpineStyle {
  const SpineStyle({
    required this.color,
    required this.textColor,
    required this.heightFactor,
    required this.thickness,
    required this.bands,
  });

  final Color color;
  final Color textColor;

  /// Share of the shelf height, from 0.78 to 1.
  final double heightFactor;

  /// Width of the spine in logical pixels, from the length of the work.
  final double thickness;

  /// Number of thin bands near the top and the bottom (0 to 2).
  final int bands;
}

/// The colours a spine can take in [palette]: shades between the main and
/// the secondary colour, and a few with the accent, so the shelves keep the
/// 60/30/10 balance. The middle shades are left out: neither colour of the
/// theme would read well on them.
List<Color> spineColors(ShudianPalette palette) {
  final b = palette.background;
  final i = palette.ink;
  final a = palette.accent;
  final dark = palette.brightness == Brightness.dark;
  return [
    for (final t in const [0.12, 0.2, 0.3, 0.68, 0.8, 0.92])
      Color.lerp(b, i, t)!,
    // Accent-tinted spines, about one in ten.
    Color.lerp(b, a, dark ? 0.55 : 0.75)!,
  ];
}

/// WCAG contrast ratio between two colours (1 to 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Stable, well spread hash of an id (FNV-1a, 32 bits).
int stableHash(String text) {
  var hash = 0x811C9DC5;
  for (final unit in text.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash;
}

/// Rough length of a work in "episodes", to compare anime and manga.
double workLength(Progress progress) {
  final total = progress.total;
  if (total == null || total <= 0) return 0;
  final weight = switch (progress.unit) {
    ProgressUnit.episode => 1.0,
    ProgressUnit.chapter => 0.25,
    ProgressUnit.volume => 2.5,
  };
  return total * weight;
}

// Kept wide enough to tap; the list view has full-size rows.
const minSpineThickness = 24.0;
const maxSpineThickness = 56.0;
const _unknownThickness = 32.0;

/// Thickness from the length, on a log scale: a film-length work is thin,
/// a 1000-episode one is the thickest.
double spineThickness(Progress progress) {
  final length = workLength(progress);
  if (length <= 0) return _unknownThickness;
  final t = (math.log(length) / math.log(1000)).clamp(0.0, 1.0);
  return minSpineThickness + (maxSpineThickness - minSpineThickness) * t;
}

SpineStyle spineFor(Work work, ShudianPalette palette) {
  final hash = stableHash(work.id);
  final colors = spineColors(palette);
  // One in ten spines takes the accent colour, the rest the shades.
  final accent = hash % 10 == 0;
  final color = accent
      ? colors.last
      : colors[(hash >> 4) % (colors.length - 1)];
  // The darker and the lighter colour of the theme: the text takes the one
  // with more contrast against the spine.
  final dark = palette.brightness == Brightness.dark
      ? palette.background
      : palette.ink;
  final light = palette.brightness == Brightness.dark
      ? palette.ink
      : palette.background;
  final textColor = contrastRatio(color, dark) >= contrastRatio(color, light)
      ? dark
      : light;
  return SpineStyle(
    color: color,
    textColor: textColor,
    heightFactor: 0.78 + ((hash >> 8) % 23) / 100,
    thickness: spineThickness(work.progress),
    bands: (hash >> 16) % 3,
  );
}
