import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: const Color(0xFF8B7B6B),
    primaryColorLight: const Color(0xFFE4D7C8),
    primaryColorDark: const Color(0xFF4D4135),
    scaffoldBackgroundColor: const Color(0xFFF9F6F2),
    cardColor: const Color(0xFFFFFFFF),
    textTheme: GoogleFonts.latoTextTheme(ThemeData.light().textTheme).copyWith(
      bodyLarge: const TextStyle(color: Color(0xFF4A3F35)),
      bodyMedium: const TextStyle(color: Color(0xFF5A4D41)),
      titleLarge: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4D4135)),
      titleMedium: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF4D4135)),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      iconTheme: IconThemeData(color: Color(0xFF4D4135)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF8B7B6B),
      foregroundColor: Colors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8B7B6B),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
    ),
  );
}
