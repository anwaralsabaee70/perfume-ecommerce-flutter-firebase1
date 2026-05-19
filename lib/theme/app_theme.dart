import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand colors
  static const Color goldPrimary = Color(0xFFC5A880);     // Luxury Bronze/Gold
  static const Color goldAccent = Color(0xFFE5B869);      // Bright Champagne Gold
  static const Color darkBackground = Color(0xFF0D0D0D);  // Rich Obsidian Black
  static const Color darkCard = Color(0xFF161616);        // Premium Charcoal Card
  static const Color darkDivider = Color(0xFF2C2C2C);     // Subtle Golden-Charcoal border
  
  static const Color textLight = Color(0xFFFAFAFA);       // Pristine White
  static const Color textMuted = Color(0xFFA5A5A5);       // Elegant Gray
  static const Color priceGold = Color(0xFFE5B869);       // Golden color for price highlights
  static const Color favoriteRed = Color(0xFFE57373);     // Soft premium rose red

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: goldPrimary,
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkCard,
      dividerColor: darkDivider,
      
      // Color scheme configuration
      colorScheme: const ColorScheme.dark(
        primary: goldPrimary,
        secondary: goldAccent,
        surface: darkCard,
        background: darkBackground,
        error: favoriteRed,
      ),

      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: goldPrimary),
        titleTextStyle: TextStyle(
          color: goldPrimary,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),

      // Text Theme with Cairo Font
      textTheme: TextTheme(
        displayLarge: GoogleFonts.cairo(fontSize: 32, fontWeight: FontWeight.bold, color: textLight),
        displayMedium: GoogleFonts.cairo(fontSize: 26, fontWeight: FontWeight.bold, color: textLight),
        titleLarge: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: goldPrimary),
        titleMedium: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold, color: textLight),
        bodyLarge: GoogleFonts.cairo(fontSize: 15, color: textLight),
        bodyMedium: GoogleFonts.cairo(fontSize: 13, color: textMuted),
        labelLarge: GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.bold, color: darkBackground),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: goldPrimary,
          foregroundColor: darkBackground,
          elevation: 2,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: goldPrimary,
          side: const BorderSide(color: goldPrimary, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.cairo(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: darkDivider, width: 0.5),
        ),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkCard,
        selectedItemColor: goldAccent,
        unselectedItemColor: textMuted,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
