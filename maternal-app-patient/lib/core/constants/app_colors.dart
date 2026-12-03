import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

/// Master Design System Color Palette for Maternal Health Application.
/// Aliased to [ChiguruTheme] tokens so Mobile, Web, and Doctor Desktop
/// share an identical visual identity.
abstract final class AppColors {
  // --- Brand & Core Colors ---
  static const Color primary = ChiguruTheme.inkPrimary;
  static const Color accent = ChiguruTheme.emeraldPrimary;
  static const Color accentLight = Color(0xFFE6F4EF);

  /// Terracotta / Warm Rose — maternal health highlights & recovery accents
  static const Color roseAccent = ChiguruTheme.terracottaAccent;
  static const Color roseLight = Color(0xFFFDF1EC);

  /// Emerald / Teal — safe vitals, medical badges, status indicators
  static const Color tealAccent = ChiguruTheme.riskNormal;
  static const Color tealLight = Color(0xFFECFDF5);

  /// Lavender Light — postnatal recovery & mental wellness accents
  static const Color lavenderLight = Color(0xFFF3E8FF);
  static const Color lavenderDark = Color(0xFF7E22CE);

  /// Slate Text & Secondary Body
  static const Color darkSlate = ChiguruTheme.inkPrimary;
  static const Color textSecondary = ChiguruTheme.inkSecondary;

  /// Dividers, outlines, card borders
  static const Color border = ChiguruTheme.borderLight;

  // --- Surfaces ---
  static const Color background = ChiguruTheme.surfaceLight;
  static const Color surface = ChiguruTheme.cardLight;
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // --- Semantic Clinical Risk Aliases ---
  static const Color riskNormal = ChiguruTheme.riskNormal;
  static const Color riskWatch = ChiguruTheme.riskWatch;
  static const Color riskHighP1 = ChiguruTheme.riskHighP1;
  static const Color riskCriticalP0 = ChiguruTheme.riskCriticalP0;

  // --- Legacy aliases ---
  static const Color secondary = accent;
}
