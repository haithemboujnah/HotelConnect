// lib/theme/app_themes.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemes {
  // 🌙 THÈME SOMBRE (ton design actuel)
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0F2027),
      primaryColor: Colors.amber,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF203A43),
        foregroundColor: Colors.white,
      ),
      cardColor: const Color(0xFF203A43),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF203A43),
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.white54,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFF0F2027),
      ),
    );
  }

  // ☀️ THÈME CLAIR
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF5F5F5),
      primaryColor: const Color(0xFF203A43),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF203A43),
        foregroundColor: Colors.white,
      ),
      cardColor: Colors.white,
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme).apply(
        bodyColor: const Color(0xFF1A1A1A),
        displayColor: const Color(0xFF1A1A1A),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Color(0xFF203A43),
        unselectedItemColor: Colors.black54,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Colors.white,
      ),
    );
  }
}