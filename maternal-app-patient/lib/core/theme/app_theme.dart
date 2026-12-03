import 'package:chiguru_app_interface/core/constants/app_colors.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static final ThemeData lightTheme = ChiguruTheme.lightTheme.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.light(
      primary: ChiguruTheme.emeraldPrimary,
      onPrimary: Colors.white,
      secondary: ChiguruTheme.terracottaAccent,
      onSecondary: Colors.white,
      tertiary: ChiguruTheme.riskNormal,
      onTertiary: Colors.white,
      surface: ChiguruTheme.cardLight,
      onSurface: ChiguruTheme.inkPrimary,
      onSurfaceVariant: ChiguruTheme.inkSecondary,
      outline: ChiguruTheme.borderLight,
      error: ChiguruTheme.riskCriticalP0,
      onError: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: ChiguruTheme.inkPrimary,
      iconTheme: IconThemeData(color: ChiguruTheme.inkPrimary),
      elevation: 0,
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: ChiguruTheme.inkPrimary,
      ),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        color: ChiguruTheme.inkPrimary,
        fontWeight: FontWeight.w800,
        fontSize: 28,
      ),
      headlineMedium: TextStyle(
        color: ChiguruTheme.inkPrimary,
        fontWeight: FontWeight.w800,
        fontSize: 22,
      ),
      headlineSmall: TextStyle(
        color: ChiguruTheme.inkPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 18,
      ),
      titleLarge: TextStyle(
        color: ChiguruTheme.inkPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 18,
      ),
      titleMedium: TextStyle(
        color: ChiguruTheme.inkPrimary,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
      bodyLarge: TextStyle(color: ChiguruTheme.inkPrimary, fontSize: 15.5),
      bodyMedium: TextStyle(color: ChiguruTheme.inkSecondary, fontSize: 14),
      bodySmall: TextStyle(color: ChiguruTheme.inkSecondary, fontSize: 12.5),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.border, width: 1.3),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.accent,
      unselectedItemColor: AppColors.textSecondary,
      elevation: 0,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.accent, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
    ),
  );

  static final ThemeData darkTheme = ChiguruTheme.darkTheme.copyWith(
    cardTheme: CardThemeData(
      color: ChiguruTheme.cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: ChiguruTheme.borderDark, width: 1.2),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: ChiguruTheme.cardDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: ChiguruTheme.borderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: ChiguruTheme.borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(
          color: ChiguruTheme.emeraldPrimary,
          width: 1.5,
        ),
      ),
    ),
  );

  // --- Common Theme Tokens & Color Aliases ---
  static const Color darkSlate = AppColors.darkSlate;
  static const Color lavenderLight = AppColors.lavenderLight;
  static const Color roseAccent = AppColors.roseAccent;
  static const Color tealAccent = AppColors.tealAccent;
  static const Color accent = AppColors.accent;
  static const Color accentLight = AppColors.accentLight;
  static const Color primary = AppColors.primary;
  static const Color surface = AppColors.surface;
  static const Color borderBg = AppColors.border;
  static const Color textSecondary = AppColors.textSecondary;
}
