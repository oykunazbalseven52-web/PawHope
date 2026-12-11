import 'package:material_ui/material_ui.dart';

/// PawHope color tokens. Screens must use these instead of raw colors.
class AppColors {
  AppColors._();

  // Brand palette (PROJECT_SPEC.md 4.2).
  static const Color background = Color(0xFFF8F5ED);
  static const Color primary = Color(0xFFEBA66B);
  static const Color secondary = Color(0xFF829B80);
  static const Color accent = Color(0xFFE9D5BD);
  static const Color darkText = Color(0xFF292D2A);

  // Derived tokens.
  static const Color surface = Color(0xFFFFFFFF);
  static const Color mutedText = Color(0x99292D2A); // darkText at 60%
  static const Color urgent = Color(0xFFC4473A);
  static const Color shadow = Color(0x14292D2A); // darkText at 8%
  static const Color primaryDeep = Color(0xFF9A5A23);
  static const Color secondaryDeep = Color(0xFF4F6A4D);
  static const Color primarySoft = Color(0xFFF7E3D0);
  static const Color secondarySoft = Color(0xFFDDE6DC);
}
