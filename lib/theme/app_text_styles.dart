import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Typography (PROJECT_SPEC.md 4.3). Fonts are bundled assets (OFL).
class AppTextStyles {
  AppTextStyles._();

  static const String displayFont = 'Fraunces';
  static const String bodyFont = 'PlusJakartaSans';

  static TextTheme textTheme() {
    const display = TextStyle(
      fontFamily: displayFont,
      color: AppColors.darkText,
    );
    const body = TextStyle(fontFamily: bodyFont, color: AppColors.darkText);

    return TextTheme(
      displaySmall: display.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.5,
      ),
      headlineMedium: display.copyWith(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.3,
      ),
      headlineSmall: display.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      titleLarge: body.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.25,
      ),
      titleMedium: body.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleSmall: body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      bodyLarge: body.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
      ),
      bodyMedium: body.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: AppColors.mutedText,
      ),
      bodySmall: body.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: AppColors.mutedText,
      ),
      labelLarge: body.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
      labelMedium: body.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      labelSmall: body.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    );
  }
}
