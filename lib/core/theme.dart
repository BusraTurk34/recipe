import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // 🎨 Butik Renk Paleti - Sıcak, renkli ve davetkar
  static const Color primaryColor = Color(0xFFE85D4A);     // Sıcak mercan kırmızı
  static const Color primaryDark = Color(0xFFD04A38);
  static const Color primaryLight = Color(0xFFFF8A7A);
  static const Color secondaryColor = Color(0xFF2BAE9E);   // Turkuaz
  static const Color accentGold = Color(0xFFF5A623);       // Altın sarısı
  static const Color accentPurple = Color(0xFF8B5CF6);     // Mor vurgu
  static const Color accentPink = Color(0xFFEC4899);       // Pembe vurgu
  static const Color backgroundColor = Color(0xFFFAF7F5);  // Krem beyaz
  static const Color surfaceColor = Colors.white;
  static const Color cardBg = Color(0xFFFFFBF8);           // Sıcak kart arka planı
  static const Color textPrimary = Color(0xFF2D2523);
  static const Color textSecondary = Color(0xFF7C7270);
  static const Color errorColor = Color(0xFFE53E3E);
  static const Color starColor = Color(0xFFFFB800);

  // Kategori renkleri
  static const List<Color> categoryColors = [
    Color(0xFFFF6B6B), // Kırmızı
    Color(0xFF4ECDC4), // Turkuaz
    Color(0xFFFFE66D), // Sarı
    Color(0xFF95E1D3), // Açık yeşil
    Color(0xFFF38181), // Pembe
    Color(0xFFAA96DA), // Lavanta
    Color(0xFF78C4D4), // Mavi
    Color(0xFFFFB347), // Turuncu
    Color(0xFFA8E6CF), // Nane yeşili
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        error: errorColor,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: backgroundColor,
      textTheme: GoogleFonts.poppinsTextTheme().copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16,
          color: textPrimary,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          color: textSecondary,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12,
          color: textSecondary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: primaryColor.withValues(alpha: 0.4),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: errorColor),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: cardBg,
      ),
    );
  }
}
