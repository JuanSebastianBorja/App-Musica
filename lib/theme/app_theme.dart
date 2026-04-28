import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color spotifyGreen = Color(0xFF1DB954);
  static const Color backgroundBlack = Color(0xFF000000);
  static const Color surfaceBlack = Color(0xFF121212);
  static const Color cardBlack = Color(0xFF1E1E1E);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textGrey = Color(0xFFB3B3B3);

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundBlack,
    primaryColor: spotifyGreen,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.outfit(
        color: textWhite,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
      ),
      iconTheme: const IconThemeData(color: textWhite),
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      bodyLarge: GoogleFonts.inter(color: textWhite, fontSize: 16),
      bodyMedium: GoogleFonts.inter(color: textGrey, fontSize: 14),
      titleLarge: GoogleFonts.outfit(color: textWhite, fontSize: 22, fontWeight: FontWeight.bold),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceBlack,
      hintStyle: GoogleFonts.inter(color: textGrey),
      prefixIconColor: textGrey,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: spotifyGreen, width: 2),
      ),
    ),
    colorScheme: const ColorScheme.dark(
      primary: spotifyGreen,
      surface: surfaceBlack,
    ),
    cardTheme: CardThemeData(
      color: cardBlack,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 0,
    ),
  );
}
