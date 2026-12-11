import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Maps category data (icon name, color hex) to Flutter values.
class CategoryStyle {
  CategoryStyle._();

  static const Map<String, IconData> _icons = {
    'restaurant': Icons.restaurant_rounded,
    'home': Icons.bed_rounded,
    'medical_services': Icons.medical_services_rounded,
    'pets': Icons.sports_baseball_rounded,
    'water_drop': Icons.soap_rounded,
  };

  static IconData icon(String iconName) =>
      _icons[iconName] ?? Icons.pets_rounded;

  /// Parses "#RRGGBB" into a soft tile tint.
  static Color tint(String colorHex) {
    final value = int.tryParse(colorHex.replaceFirst('#', ''), radix: 16);
    if (value == null) return AppColors.accent;
    return Color(0xFF000000 | value).withValues(alpha: 0.35);
  }
}
