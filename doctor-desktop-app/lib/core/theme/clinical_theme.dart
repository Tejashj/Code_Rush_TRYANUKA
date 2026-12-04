import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// High-contrast dark-mode clinical design system for the Chiguru PHC
/// Doctor Command Center.
abstract final class ClinicalTheme {
  static const Color bgCanvas = ChiguruTheme.surfaceDark;
  static const Color bgSurface = Color(0xFF121C19);
  static const Color bgElevated = Color(0xFF1A2824);
  static const Color bgCard = ChiguruTheme.cardDark;
  static const Color borderSubtle = ChiguruTheme.borderDark;
  static const Color borderStrong = Color(0xFF364D46);

  static const Color primaryTeal = ChiguruTheme.emeraldPrimary;
  static const Color accentBlue = Color(0xFF38BDF8);
  static const Color p0Red = ChiguruTheme.riskCriticalP0;
  static const Color p1Amber = ChiguruTheme.riskHighP1;
  static const Color p2Yellow = ChiguruTheme.riskWatch;
  static const Color safeGreen = ChiguruTheme.riskNormal;
  static const Color violetAccent = ChiguruTheme.terracottaAccent;

  static const Color textPrimary = Color(0xFFF8FAF9);
  static const Color textSecondary = Color(0xFF9EB3AB);
  static const Color textMuted = Color(0xFF6E857D);

  static Color severityColor(RiskSeverity severity) =>
      ChiguruTheme.colorForSeverity(severity);

  static ThemeData lightTheme() => ChiguruTheme.lightTheme;

  static ThemeData darkTheme() {
    final base = ChiguruTheme.darkTheme;
    return base.copyWith(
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
