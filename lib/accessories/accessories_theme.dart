import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AccessoriesTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Bodoni Moda',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF000000),
        primary: const Color(0xFF000000),
        secondary: const Color(0xFF967241), // Tan/Bronze accent from references
        surface: Colors.white,
      ),
      primaryColor: const Color(0xFF000000),
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.black,
          side: const BorderSide(color: Colors.black),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),
      cardTheme: const CardThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        elevation: 0,
        color: Colors.white,
      ),
      textTheme: TextTheme(
        // High-fashion Serif for Hero/Titles (Matching Odesta look)
        displayLarge: GoogleFonts.bodoniModa(
          fontSize: 42,
          fontWeight: FontWeight.w700,
          color: Colors.black,
          letterSpacing: -0.5,
          height: 1.1,
        ),
        displayMedium: GoogleFonts.bodoniModa(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: Colors.black,
          height: 1.2,
        ),
        // Stylish Serif for Section Headings
        headlineMedium: GoogleFonts.bodoniModa(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
        // Modern Sans for Product Titles in Grids
        titleLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: Colors.black,
        ),
        // Clean Body Text
        bodyLarge: GoogleFonts.inter(
          fontSize: 14,
          color: Colors.black,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 12,
          color: Colors.black87,
        ),
        // Small Labels / Caps
        labelLarge: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
          color: Colors.black,
        ),
      ),
    );
  }
}
