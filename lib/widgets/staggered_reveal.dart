import 'package:material_ui/material_ui.dart';

import '../utils/motion.dart';

/// Fades and slides a child in once, delayed by its [index] in a list.
/// Used for product cards appearing in grids and carousels.
class StaggeredReveal extends StatelessWidget {
  const StaggeredReveal({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return child;
    // Cap the delay so items far down the list do not wait too long.
    final delay = (index.clamp(0, 8)) * 60;
    final total = Motion.slow.inMilliseconds + delay;
    final start = delay / total;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, t, child) {
        final v = Curves.easeOutCubic.transform(
          ((t - start) / (1 - start)).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - v)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
