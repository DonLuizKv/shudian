import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'book_spine.dart';

/// Carries a book from the shelf to its open page. When it leaves from a
/// spine it turns on itself and shows the cover halfway; a cover just flies.
class BookHero extends StatelessWidget {
  const BookHero({super.key, required this.tag, required this.child});

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Hero(tag: tag, flightShuttleBuilder: _shuttle, child: child);

  static Widget _shuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final push = direction == HeroFlightDirection.push;
    final shelfHero = (push ? fromContext : toContext).widget as Hero;
    final pageHero = (push ? toContext : fromContext).widget as Hero;
    if (shelfHero.child is! SpineFace) {
      return pageHero.child;
    }
    // In both directions the value goes from shelf (0) to page (1).
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(animation.value);
        final spinePhase = t < 0.5;
        final angle = spinePhase
            ? t / 0.5 * (math.pi / 2)
            : (t - 1) / 0.5 * (math.pi / 2);
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0015)
            ..rotateY(angle),
          child: FittedBox(
            fit: BoxFit.fill,
            child: spinePhase ? shelfHero.child : pageHero.child,
          ),
        );
      },
    );
  }
}
