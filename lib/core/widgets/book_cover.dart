import 'package:material_ui/material_ui.dart';

import '../../data/model/work.dart';
import '../theme/shudian_themes.dart';
import '../theme/spines.dart';

/// Front cover of a book. Shows the thumbnail when [image] is given;
/// otherwise a cover is composed from the title, in the spine's colour.
class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.work,
    this.width = 120,
    this.image,
  });

  /// Covers keep the 2:3 proportion of a book.
  static const aspect = 2 / 3;

  final Work work;
  final double width;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = spineFor(work, palette);
    final height = width / aspect;
    final radius = BorderRadius.circular(width * 0.04);
    if (image != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image(
          image: image!,
          width: width,
          height: height,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (context, _, _) =>
              _composed(palette, style, height, radius),
        ),
      );
    }
    return _composed(palette, style, height, radius);
  }

  Widget _composed(
    ShudianPalette palette,
    SpineStyle style,
    double height,
    BorderRadius radius,
  ) {
    final text = style.textColor;
    // Too small to read: only the colour and a band.
    if (width < 64) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: style.color, borderRadius: radius),
        alignment: Alignment.topLeft,
        padding: EdgeInsets.all(width * 0.14),
        child: Container(
          width: width * 0.4,
          height: 2,
          color: text.withValues(alpha: 0.5),
        ),
      );
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: style.color, borderRadius: radius),
      padding: EdgeInsets.all(width * 0.09),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: width * 0.22,
            height: 2,
            color: text.withValues(alpha: 0.5),
          ),
          SizedBox(height: width * 0.08),
          Expanded(
            child: Text(
              work.title,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: palette.headingFont,
                fontWeight: FontWeight.w600,
                fontSize: width * 0.13,
                height: 1.15,
                color: text,
              ),
            ),
          ),
          Text(
            work.kind.label.toUpperCase(),
            style: TextStyle(
              fontFamily: palette.bodyFont,
              fontSize: (width * 0.075).clamp(8.0, 13.0),
              letterSpacing: 1.5,
              color: text.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}
