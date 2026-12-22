import 'package:flutter/material.dart';

/// AppTheme provides a centralized design system for SeaGuardian.
/// Designed for high visibility under maritime daylight conditions as well as night mode.
class AppTheme {
  // Brand Colors
  static const Color primaryBlue = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color oceanDeep = Color(0xFF0A192F);
  static const Color oceanNavy = Color(0xFF102A43);
  static const Color accentCyan = Color(0xFF00B4D8);

  // Background & Surface
  static const Color backgroundLight = Color(0xFFF4F7FB);
  static const Color surfaceWhite = Colors.white;
  static const Color cardBorder = Color(0xFFE2E8F0);

  // Status & Alert Colors
  static const Color statusGreen = Color(0xFF10B981);
  static const Color statusGreenLight = Color(0xFFD1FAE5);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusWarningLight = Color(0xFFFEF3C7);
  static const Color statusDanger = Color(0xFFEF4444);
  static const Color statusDangerLight = Color(0xFFFEE2E2);
  static const Color statusInfo = Color(0xFF3B82F6);
  static const Color statusInfoLight = Color(0xFFDBEAFE);

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: accentCyan,
        surface: surfaceWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceWhite,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
      ),
      fontFamily: 'Roboto',
    );
  }
}
