import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'pressable_scale.dart';

/// Round icon button (back, close, quantity). 48 dp hit target.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    this.onPressed,
    this.size = 44,
    this.background = AppColors.surface,
    this.foreground = AppColors.darkText,
    this.elevated = true,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final Color background;
  final Color foreground;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: PressableScale(
        onTap: onPressed,
        pressedScale: 0.9,
        child: SizedBox(
          width: size < 48 ? 48 : size,
          height: size < 48 ? 48 : size,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: enabled ? background : background.withValues(alpha: 0.5),
                shape: BoxShape.circle,
                boxShadow: elevated && enabled ? AppShadows.card : null,
              ),
              child: Icon(
                icon,
                size: size * 0.46,
                color: enabled ? foreground : foreground.withValues(alpha: 0.3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
