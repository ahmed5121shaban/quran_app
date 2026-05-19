import 'package:flutter/material.dart';

class AppTheme {
  static const Color gold = Color(0xFFC8A45C);
  static const Color goldLight = Color(0xFFD4B06A);

  static const Color creamBg = Color(0xFFFDF6E3);
  static const Color paperBg = Color(0xFFF5F0E8);

  static const Color darkBg = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: paperBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: gold,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: gold),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFF1A1A1A), fontSize: 22, height: 2),
        bodyMedium: TextStyle(color: Color(0xFF333333), fontSize: 16),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      appBarTheme: AppBarTheme(
        backgroundColor: darkSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: gold,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: gold),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontSize: 22, height: 2),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 16),
      ),
    );
  }

  static BoxDecoration glassDecoration({Color? bg}) {
    return BoxDecoration(
      color: (bg ?? Colors.black).withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.2),
        width: 1,
      ),
    );
  }
}
