import 'package:flutter/material.dart';

/// Paleta de colores de la app Plan (misma familia visual que Share).
class PlanColors {
  PlanColors._();

  static const Color primary = Color(0xFF3D5AFE);
  static const Color primaryDark = Color(0xFF2A3EB1);
  static const Color accent = Color(0xFFFFA000);
  static const Color background = Color(0xFFF5F6FA);
  static const Color error = Color(0xFFE53935);

  static const List<Color> cardLabels = [
    Color(0xFF1CC29F),
    Color(0xFFFFA000),
    Color(0xFFE53935),
    Color(0xFF3D5AFE),
    Color(0xFF8E24AA),
  ];

  static ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primary),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        foregroundColor: Colors.white,
      ),
    );
  }
}
