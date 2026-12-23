import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  static TextTheme get textTheme => TextTheme(
        displaySmall: _style(36, FontWeight.w800, height: 1.1, letterSpacing: -1),
        headlineLarge: _style(32, FontWeight.w800, height: 1.15, letterSpacing: -0.8),
        headlineMedium: _style(28, FontWeight.w700, height: 1.2, letterSpacing: -0.6),
        headlineSmall: _style(24, FontWeight.w700, height: 1.25, letterSpacing: -0.4),
        titleLarge: _style(20, FontWeight.w700, height: 1.3),
        titleMedium: _style(16, FontWeight.w600, height: 1.35),
        titleSmall: _style(14, FontWeight.w600, height: 1.35),
        bodyLarge: _style(16, FontWeight.w400, height: 1.5),
        bodyMedium: _style(14, FontWeight.w400, height: 1.5),
        bodySmall: _style(12, FontWeight.w400, height: 1.45),
        labelLarge: _style(14, FontWeight.w600),
        labelMedium: _style(12, FontWeight.w600),
        labelSmall: _style(11, FontWeight.w600, letterSpacing: 0.2),
      );

  static TextStyle _style(
    double size,
    FontWeight weight, {
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: AppColors.textPrimary,
    );
  }
}
