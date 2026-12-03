import 'package:flutter/material.dart';

class AppTheme {
  // Calming Dark Mode Optimized Palette
  static const Color spaceDark = Color(0xFF0F0E17);        // Main background
  static const Color surfaceDeep = Color(0xFF1E1C2A);      // Cards & Sheets
  static const Color lavenderPrimary = Color(0xFFD6C8FF);  // Calming Lavender
  static const Color lavenderMuted = Color(0xFF7C6E9F);
  static const Color sageGreen = Color(0xFF8CD8A2);        // Healing Accent
  static const Color coralAlert = Color(0xFFFF8E8E);       // Emergency / Crisis
  static const Color textLight = Color(0xFFFFFFFE);        // Primary text
  static const Color textMuted = Color(0xFFA7A6B4);        // Muted labels

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: spaceDark,
      colorScheme: const ColorScheme.dark(
        primary: lavenderPrimary,
        secondary: sageGreen,
        surface: surfaceDeep,
        error: coralAlert,
        onPrimary: spaceDark,
        onSecondary: spaceDark,
        onSurface: textLight,
        onError: spaceDark,
      ),
      cardTheme: CardThemeData(
        color: surfaceDeep,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF28253B), width: 1),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: lavenderPrimary,
        inactiveTrackColor: lavenderMuted.withValues(alpha: 0.3),
        thumbColor: lavenderPrimary,
        valueIndicatorColor: surfaceDeep,
        valueIndicatorTextStyle: const TextStyle(color: textLight, fontWeight: FontWeight.bold),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return sageGreen;
          return Colors.grey;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return sageGreen.withValues(alpha: 0.5);
          return Colors.grey.withValues(alpha: 0.3);
        }),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textLight,
          fontSize: 24,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
        titleLarge: TextStyle(
          color: textLight,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.25,
        ),
        bodyLarge: TextStyle(
          color: textLight,
          fontSize: 16,
          fontWeight: FontWeight.w500, // Slightly bolder for read accessibility
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: textMuted,
          fontSize: 14,
          fontWeight: FontWeight.normal,
          height: 1.4,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lavenderPrimary,
          foregroundColor: spaceDark,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: lavenderPrimary,
        unselectedItemColor: textMuted,
        backgroundColor: surfaceDeep,
        elevation: 8,
      ),
    );
  }
}
