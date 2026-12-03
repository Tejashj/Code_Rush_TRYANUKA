import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// High-contrast dark-mode clinical design system for the Malnad PHC
/// Doctor Command Center.
abstract final class ClinicalTheme {
  static const Color bgCanvas = Color(0xFF070B14);
  static const Color bgSurface = Color(0xFF0D1321);
  static const Color bgElevated = Color(0xFF131B2E);
  static const Color bgCard = Color(0xFF101828);
  static const Color borderSubtle = Color(0xFF1F2A44);
  static const Color borderStrong = Color(0xFF2E3D5E);

  static const Color primaryTeal = Color(0xFF14B8A6);
  static const Color accentBlue = Color(0xFF38BDF8);
  static const Color p0Red = Color(0xFFFF4757);
  static const Color p1Amber = Color(0xFFFF9F1A);
  static const Color p2Yellow = Color(0xFFFACC15);
  static const Color safeGreen = Color(0xFF2ED573);
  static const Color violetAccent = Color(0xFFA78BFA);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static Color severityColor(RiskSeverity severity) => switch (severity) {
        RiskSeverity.critical => p0Red,
        RiskSeverity.high => p1Amber,
        RiskSeverity.moderate => p2Yellow,
        RiskSeverity.low => safeGreen,
      };

  static ThemeData darkTheme() {
    const scheme = ColorScheme.dark(
      primary: primaryTeal,
      secondary: accentBlue,
      tertiary: violetAccent,
      error: p0Red,
      surface: bgSurface,
      onSurface: textPrimary,
      outline: borderSubtle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: bgCanvas,
      cardColor: bgCard,
      dividerColor: borderSubtle,
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: bgSurface,
        selectedIconTheme: IconThemeData(color: primaryTeal, size: 22),
        unselectedIconTheme: IconThemeData(color: textMuted, size: 20),
        selectedLabelTextStyle: TextStyle(
          color: primaryTeal,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: textSecondary,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        indicatorColor: Color(0x2614B8A6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryTeal, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: bgElevated,
        side: const BorderSide(color: borderSubtle),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(bgElevated),
        dataRowColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryTeal.withValues(alpha: 0.14);
          }
          if (states.contains(WidgetState.hovered)) {
            return Colors.white.withValues(alpha: 0.04);
          }
          return Colors.transparent;
        }),
        headingTextStyle: const TextStyle(
          color: textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
        ),
        dataTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 13,
        ),
        dividerThickness: 0.6,
      ),
    );
  }
}
