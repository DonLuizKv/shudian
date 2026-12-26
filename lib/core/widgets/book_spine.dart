import 'package:material_ui/material_ui.dart';

import '../../data/model/work.dart';
import '../theme/shudian_themes.dart';
import '../theme/spines.dart';
import 'book_hero.dart';

/// A book seen from its spine, drawn from the work: colour, height and
/// thickness come from [spineFor].
class BookSpine extends StatelessWidget {
  const BookSpine({
    super.key,
    required this.work,
    required this.shelfHeight,
    this.onTap,
    this.heroTag,
  });

  final Work work;
  final double shelfHeight;
  final VoidCallback? onTap;

  /// Tag of the [BookHero] that carries the book to its page.
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final style = spineFor(work, context.palette);
    final height = shelfHeight * style.heightFactor;
    final face = SpineFace(work: work, style: style, height: height);
    return Semantics(
      button: true,
      label: '${work.title}, ${work.status.label}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: style.thickness,
          height: shelfHeight,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: heroTag == null
                ? face
                : BookHero(tag: heroTag!, child: face),
          ),
        ),
      ),
    );
  }
}

/// The painted spine itself, also used while the book flies to its page.
class SpineFace extends StatelessWidget {
  const SpineFace({
    super.key,
    required this.work,
    required this.style,
    required this.height,
  });

  final Work work;
  final SpineStyle style;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final band = style.textColor.withValues(alpha: 0.35);
    return Container(
      width: style.thickness,
      height: height,
      decoration: BoxDecoration(
        color: style.color,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Column(
        children: [
          SizedBox(height: height * 0.07),
          for (var i = 0; i < style.bands; i++)
            Container(
              height: 1.5,
              margin: const EdgeInsets.only(bottom: 3),
              color: band,
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: RotatedBox(
                quarterTurns: 1,
                child: Text(
                  work.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: palette.headingFont,
                    fontWeight: FontWeight.w600,
                    fontSize: (style.thickness * 0.42).clamp(10.0, 15.0),
                    color: style.textColor,
                  ),
                ),
              ),
            ),
          ),
          for (var i = 0; i < style.bands; i++)
            Container(
              height: 1.5,
              margin: const EdgeInsets.only(top: 3),
              color: band,
            ),
          SizedBox(height: height * 0.07),
        ],
      ),
    );
  }
}
