import 'package:flutter/material.dart';

/// Colours and type for a minimal, professional surface: one accent, soft
/// neutral greys, generous spacing, no decoration that does not carry meaning.
class AppColors {
  const AppColors._();

  static const Color ink = Color(0xFF0D1220);
  static const Color inkSoft = Color(0xFF4A5364);
  static const Color inkMuted = Color(0xFF7C8598);
  static const Color accent = Color(0xFF4F46E5);
  static const Color accentSoft = Color(0xFFEEF0FF);
  static const Color accentDeep = Color(0xFF3730A3);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF7F8FC);
  static const Color border = Color(0xFFE7E9F1);
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFE9F9EF);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFDEDED);
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const ColorScheme scheme = ColorScheme.light(
      primary: AppColors.accent,
      onPrimary: Colors.white,
      secondary: AppColors.violet,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.danger,
    );

    final TextTheme text = const TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.1,
        color: AppColors.ink,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        color: AppColors.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        height: 1.3,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        height: 1.4,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      bodyLarge: TextStyle(
        fontSize: 15.5,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: AppColors.inkSoft,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        height: 1.45,
        color: AppColors.inkSoft,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: AppColors.inkMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(color: AppColors.ink, size: 22),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
