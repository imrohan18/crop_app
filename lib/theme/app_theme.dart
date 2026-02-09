import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AppTheme {
  // GreenField Color Palette
  static const Color leafGreen = Color(0xFF2E7D32); // Primary
  static const Color soilBrown = Color(0xFF5D4037); // Secondary
  static const Color sunYellow = Color(0xFFFFC107); // Accent
  static const Color warmWhite = Color(0xFFFDFCF5); // Background
  static const Color darkText = Color(0xFF1B1B1B); // High contrast text
  static const Color lightText = Color(0xFFF5F5F5); // Text on dark bg
  
  // Additional modern colors
  static const Color skyBlue = Color(0xFF87CEEB);
  static const Color sunsetOrange = Color(0xFFFF6B35);
  static const Color lavender = Color(0xFFE6E6FA);
  static const Color mintGreen = Color(0xFF98FB98);

  // Font families
  static TextStyle get headingFont => GoogleFonts.poppins(
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );
  
  static TextStyle get bodyFont => GoogleFonts.inter(
    fontWeight: FontWeight.normal,
    letterSpacing: 0.25,
  );
  
  static TextStyle get buttonFont => GoogleFonts.roboto(
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );
  
  static TextStyle get displayFont => GoogleFonts.playfairDisplay(
    fontWeight: FontWeight.bold,
    letterSpacing: -1.0,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: leafGreen,
      scaffoldBackgroundColor: warmWhite,
      colorScheme: const ColorScheme.light(
        primary: leafGreen,
        secondary: soilBrown,
        tertiary: sunYellow,
        surface: warmWhite,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: darkText,
      ),
      
      // Typography with advanced fonts
      textTheme: TextTheme(
        displayLarge: displayFont.copyWith(
          fontSize: 48,
          color: leafGreen,
          height: 1.1,
        ),
        displayMedium: displayFont.copyWith(
          fontSize: 36,
          color: soilBrown,
          height: 1.2,
        ),
        headlineLarge: headingFont.copyWith(
          fontSize: 32,
          color: leafGreen,
        ),
        headlineMedium: headingFont.copyWith(
          fontSize: 28,
          color: soilBrown,
        ),
        headlineSmall: headingFont.copyWith(
          fontSize: 24,
          color: darkText,
        ),
        titleLarge: headingFont.copyWith(
          fontSize: 22,
          color: darkText,
        ),
        titleMedium: headingFont.copyWith(
          fontSize: 18,
          color: darkText,
        ),
        bodyLarge: bodyFont.copyWith(
          fontSize: 18,
          color: darkText,
          height: 1.5,
        ),
        bodyMedium: bodyFont.copyWith(
          fontSize: 16,
          color: darkText,
          height: 1.5,
        ),
        bodySmall: bodyFont.copyWith(
          fontSize: 14,
          color: darkText.withOpacity(0.8),
        ),
        labelLarge: buttonFont.copyWith(
          fontSize: 18,
          color: Colors.white,
          letterSpacing: 1.2,
        ),
        labelMedium: buttonFont.copyWith(
          fontSize: 16,
          color: Colors.white,
        ),
      ),

      // AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: leafGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      // Advanced Button Theme with gradients
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: leafGreen,
          foregroundColor: Colors.white,
          elevation: 8,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24), // More rounded
          ),
          textStyle: buttonFont.copyWith(
            fontSize: 18,
            letterSpacing: 1.2,
          ),
          shadowColor: leafGreen.withOpacity(0.5),
        ),
      ),
      
      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: leafGreen,
          textStyle: buttonFont.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: leafGreen,
          side: BorderSide(color: leafGreen, width: 2),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: buttonFont.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(20), // Large touch area
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: leafGreen, width: 3),
        ),
        labelStyle: GoogleFonts.poppins(
          fontSize: 16,
          color: soilBrown,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.only(bottom: 16),
      ),
      
      // Icon Theme
      iconTheme: const IconThemeData(
        size: 28,
        color: leafGreen,
      ),
    );
  }

  // Dark theme (optional but good to have basics)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: leafGreen,
      scaffoldBackgroundColor: const Color(0xFF121212),
      colorScheme: const ColorScheme.dark(
        primary: leafGreen,
        secondary: sunYellow,
        surface: Color(0xFF1E1E1E),
        onPrimary: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
    );
  }
}
