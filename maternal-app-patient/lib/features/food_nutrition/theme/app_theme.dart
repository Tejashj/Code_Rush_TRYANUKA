import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color darkBackground = Color(0xFF0F0C1B); // Deep galaxy purple-black
  static const Color cardBg = Color(0x15FFFFFF); // Glassmorphism white overlay
  static const Color borderBg = Color(0x20FFFFFF); // Subtle card border
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)], // Purple-blue gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFFF8C00), Color(0xFFFF0080)], // Sunset orange-pink gradient
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x25FFFFFF), Color(0x05FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Accent Colors
  static const Color accentCarbs = Color(0xFF00F2FE); // Cyan
  static const Color accentProtein = Color(0xFF4FACFE); // Deep Blue
  static const Color accentFat = Color(0xFFFF0844); // Neon Pink
  static const Color accentCalories = Color(0xFFF9D423); // Electric Yellow

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF8E2DE2),
        secondary: Color(0xFFFF8C00),
        surface: darkBackground,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        ThemeData.dark().textTheme,
      ),
    );
  }
}
