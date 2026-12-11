import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/motion.dart';
import 'buttons/circle_icon_button.dart';

/// − value + control. Buttons disable themselves at [min] and [max].
class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    required this.max,
    this.compact = false,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 40.0;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleIconButton(
            icon: Icons.remove_rounded,
            semanticLabel: 'Decrease quantity',
            size: size,
            elevated: false,
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: compact ? 28 : 36,
            child: AnimatedSwitcher(
              duration: Motion.of(context, Motion.fast),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: Text(
                '$value',
                key: ValueKey(value),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          CircleIconButton(
            icon: Icons.add_rounded,
            semanticLabel: 'Increase quantity',
            size: size,
            elevated: false,
            background: AppColors.darkText,
            foreground: Colors.white,
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
