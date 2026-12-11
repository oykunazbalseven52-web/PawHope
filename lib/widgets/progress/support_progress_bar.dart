import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../utils/motion.dart';

/// Animated linear progress bar.
///
/// [value] is the fulfilled share (0..1). [previewValue] optionally shows a
/// lighter segment after it, e.g. the user's selected contribution.
class SupportProgressBar extends StatelessWidget {
  const SupportProgressBar({
    super.key,
    required this.value,
    this.previewValue = 0,
    this.height = 8,
    this.color = AppColors.primary,
    this.trackColor = AppColors.accent,
    this.semanticLabel,
  });

  final double value;
  final double previewValue;
  final double height;
  final Color color;
  final Color trackColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    final preview = previewValue.clamp(0.0, 1.0 - target);
    final duration = Motion.of(context, Motion.progress);

    return Semantics(
      label: semanticLabel ?? 'Support progress',
      value: '${(target * 100).round()} percent',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: target),
            duration: duration,
            curve: Motion.enter,
            builder: (context, animated, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  return Stack(
                    children: [
                      Container(color: trackColor),
                      AnimatedPositioned(
                        duration: Motion.of(context, Motion.medium),
                        curve: Motion.enter,
                        left: width * animated,
                        top: 0,
                        bottom: 0,
                        width: width * preview,
                        child: Container(color: color.withValues(alpha: 0.4)),
                      ),
                      Container(
                        width: width * animated,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(height),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
