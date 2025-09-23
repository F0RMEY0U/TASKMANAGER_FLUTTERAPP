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
    datePickerTheme: DatePickerThemeData(
      headerBackgroundColor: const Color(0xFF8B7B6B).withValues(alpha: 0.1),
      headerHeadlineStyle: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        color: Colors.deepPurple.shade300,
      ),
      headerHelpStyle: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      dayStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
      weekdayStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.deepPurple.shade300,
      ),
      yearStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      todayBackgroundColor: WidgetStateProperty.all(Colors.deepPurple.shade300.withValues(alpha: 0.2)),
      todayForegroundColor: WidgetStateProperty.all(Colors.deepPurple.shade300),
      todayBorder: BorderSide(color: Colors.deepPurple.shade300, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      confirmButtonStyle: TextButton.styleFrom(
        foregroundColor: Colors.deepPurple.shade300,
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      cancelButtonStyle: TextButton.styleFrom(
        foregroundColor: Colors.grey.shade700.withValues(alpha: 0.7),
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: Colors.grey.shade700,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.blue,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      centerTitle: false,
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: const Color(0xFF1E1E1E),
      headerBackgroundColor: Colors.blue.shade300.withValues(alpha: 0.1),
      headerForegroundColor: Colors.white,
      headerHeadlineStyle: GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        color: Colors.blue.shade300,
      ),
      headerHelpStyle: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      dayStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w500,
      ),
      weekdayStyle: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.blue.shade300,
      ),
      yearStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      todayBackgroundColor: WidgetStateProperty.all(Colors.blue.shade300.withValues(alpha: 0.2)),
      todayForegroundColor: WidgetStateProperty.all(Colors.blue.shade300),
      todayBorder: BorderSide(color: Colors.blue.shade300, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      confirmButtonStyle: TextButton.styleFrom(
        foregroundColor: Colors.blue.shade300,
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      cancelButtonStyle: TextButton.styleFrom(
        foregroundColor: Colors.white.withValues(alpha: 0.7),
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    ),
  );
}