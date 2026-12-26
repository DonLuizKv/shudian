import 'package:material_ui/material_ui.dart';

import '../theme/shudian_themes.dart';

/// 书店 above the name, for the loading screen.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: 'Shudian, librería',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '书店',
            style: TextStyle(
              fontFamily: splashFont,
              fontWeight: FontWeight.w600,
              fontSize: 56,
              height: 1.1,
              color: palette.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Shudian',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              letterSpacing: 2,
              color: palette.ink.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 16),
          Container(width: 28, height: 3, color: palette.accent),
        ],
      ),
    );
  }
}
