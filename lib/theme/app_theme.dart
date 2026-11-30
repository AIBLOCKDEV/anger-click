import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static const Color primaryRose = Color(0xFFF43F5E);
  static const Color accentIndigo = Color(0xFF6366F1);
  static const Color softRose = Color(0xFFFECDD3);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryRose,
      primary: primaryRose,
      secondary: accentIndigo,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF9FAFB),
      cardTheme: CardThemeData(
        elevation: 2,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryRose,
      primary: const Color(0xFFFB7185),
      secondary: const Color(0xFF818CF8),
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      cardTheme: CardThemeData(
        elevation: 2,
        color: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
