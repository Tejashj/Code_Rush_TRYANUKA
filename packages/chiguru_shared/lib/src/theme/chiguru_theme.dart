import 'package:flutter/material.dart';

import '../enums/risk_severity.dart';

/// Unified Chiguru Design System shared across Mother/ASHA Mobile/Web and
/// Doctor Desktop applications.
abstract final class ChiguruTheme {
  // --- Canonical Brand & Surface Tokens ---
  static const Color emeraldPrimary = Color(0xFF0D6E52);
  static const Color terracottaAccent = Color(0xFFD96B43);
  static const Color surfaceLight = Color(0xFFF8FAF9);
  static const Color surfaceDark = Color(0xFF0F1715);
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF16221F);

  static const Color inkPrimary = Color(0xFF13221D);
  static const Color inkSecondary = Color(0xFF52665E);
  static const Color borderLight = Color(0xFFDDE5E1);
  static const Color borderDark = Color(0xFF273934);

  // --- Semantic Clinical Risk Tokens ---
  static const Color riskNormal = Color(0xFF10B981);
  static const Color riskWatch = Color(0xFFF59E0B);
  static const Color riskHighP1 = Color(0xFFEA580C);
  static const Color riskCriticalP0 = Color(0xFFDC2626);

  static Color colorForSeverity(RiskSeverity severity) => switch (severity) {
        RiskSeverity.low => riskNormal,
        RiskSeverity.moderate => riskWatch,
        RiskSeverity.high => riskHighP1,
        RiskSeverity.critical => riskCriticalP0,
      };

  static ThemeData get lightTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: emeraldPrimary,
      primary: emeraldPrimary,
      secondary: terracottaAccent,
      surface: surfaceLight,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: cardLight,
        foregroundColor: inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderLight),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emeraldPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: emeraldPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final scheme = ColorScheme.fromSeed(
      seedColor: emeraldPrimary,
      primary: emeraldPrimary,
      secondary: terracottaAccent,
      surface: surfaceDark,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: cardDark,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderDark),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: emeraldPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: emeraldPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

/// Shared clinical risk badge styled with Chiguru semantic risk tokens.
class ChiguruRiskBadge extends StatelessWidget {
  const ChiguruRiskBadge({
    super.key,
    required this.severity,
    this.label,
    this.compact = false,
  });

  final RiskSeverity severity;
  final String? label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = ChiguruTheme.colorForSeverity(severity);
    final text = label ??
        switch (severity) {
          RiskSeverity.low => 'NORMAL',
          RiskSeverity.moderate => 'WATCH',
          RiskSeverity.high => 'P1 HIGH',
          RiskSeverity.critical => 'P0 CRITICAL',
        };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: compact ? 10.5 : 11.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// Shared 16px-radius section card used across Mobile, Web, and Desktop.
class ChiguruSectionCard extends StatelessWidget {
  const ChiguruSectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? ChiguruTheme.cardDark : ChiguruTheme.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? ChiguruTheme.borderDark : ChiguruTheme.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}
