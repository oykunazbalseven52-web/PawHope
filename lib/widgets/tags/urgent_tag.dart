import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Small red "URGENT" pill.
class UrgentTag extends StatelessWidget {
  const UrgentTag({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.urgent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            size: 12,
            color: Colors.white,
          ),
          const SizedBox(width: 3),
          Text(
            'URGENT',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
