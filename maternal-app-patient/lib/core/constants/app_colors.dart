import 'package:flutter/material.dart';

/// Master Design System Color Palette for Maternal Health Application
abstract final class AppColors {
  // --- Brand & Core Colors ---
  /// Primary dark navy — used for headings, primary text, dark cards
  static const Color primary = Color(0xFF1A2040);

  /// Electric blue accent — used for interactive buttons, primary actions
  static const Color accent = Color(0xFF2563EB);

  /// Light blue tint — used for subtle backgrounds, chips, badges
  static const Color accentLight = Color(0xFFEFF6FF);

  /// Calming Rose / Pink — maternal health highlights & recovery accents
  static const Color roseAccent = Color(0xFFF43F5E);
  static const Color roseLight = Color(0xFFFFF1F2);

  /// Soft Teal — safe vitals, medical badges, status indicators
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color tealLight = Color(0xFFF0FDF4);

  /// Lavender Light — postnatal recovery & mental wellness accents
  static const Color lavenderLight = Color(0xFFF3E8FF);
  static const Color lavenderDark = Color(0xFF7E22CE);

  /// Slate Text & Secondary Body
  static const Color darkSlate = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);

  /// Dividers, outlines, card borders
  static const Color border = Color(0xFFE2E8F0);

  // --- Surfaces ---
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color white = Colors.white;
  static const Color black = Colors.black;

  // --- Legacy aliases ---
  static const Color secondary = accent;
}
