// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand colors — consistent across both themes
  static const Color primary = Color(0xFF00D4FF); // Electric cyan
  static const Color secondary = Color(0xFF0066FF); // Deep blue
  static const Color alert = Color(0xFFFF3B5C);
  static const Color warning = Color(0xFFFFB800);
  static const Color safe = Color(0xFF00D68F);

  // Dark theme surfaces
  static const Color _darkScaffold = Color(0xFF080C18);
  static const Color _darkCard = Color(0xFF0D1A2A);

  // Light theme surfaces
  static const Color _lightCard = Color(0xFFFFFFFF);

  // Clinical light mode palette (Feature 10)
  static const Color clinicalBackground = Color(0xFFF5F7FA);
  static const Color clinicalPrimary = Color(0xFF0A2463);

  // Semantic text colours (used by name in widgets)
  static const Color textPrimary = Color(0xFFE8F4FD);
  static const Color textSecondary = Color(0xFF6B8FA8);

  // Grid colours for ECG painter
  static const Color gridLineMinor = Color(0x150D8A7A);
  static const Color gridLineMajor = Color(0x250D8A7A);

  // Convenience alias (old code uses scaffoldBackground)
  static const Color scaffoldBackground = _darkScaffold;
  static const Color cardBackground = _darkCard;

  static final TextTheme _textTheme = TextTheme(
    displayMedium: GoogleFonts.inter(fontWeight: FontWeight.w800),
    headlineLarge: GoogleFonts.inter(fontWeight: FontWeight.w900),
    headlineSmall: GoogleFonts.inter(fontWeight: FontWeight.w700),
    titleLarge: GoogleFonts.inter(fontWeight: FontWeight.w600),
    titleMedium: GoogleFonts.inter(fontWeight: FontWeight.w500),
    titleSmall: GoogleFonts.inter(
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
    ),
    bodyLarge: GoogleFonts.inter(),
    bodyMedium: GoogleFonts.inter(),
    bodySmall: GoogleFonts.inter(fontSize: 12),
  );

  // ── Dark Theme ──────────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: _darkScaffold,
      textTheme: _textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        error: alert,
        surface: _darkCard,
      ),
      cardTheme: CardThemeData(
        color: _darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _darkScaffold,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 18,
          color: textPrimary,
          letterSpacing: 1,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _darkCard,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: _darkScaffold,
        hintStyle: TextStyle(color: textSecondary),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? primary : Colors.grey,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? primary.withValues(alpha: 0.3)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
    );
  }

  // ── Light Theme ─────────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: clinicalBackground,
      textTheme: _textTheme.apply(
        bodyColor: clinicalPrimary,
        displayColor: clinicalPrimary,
      ),
      colorScheme: const ColorScheme.light(
        primary: clinicalPrimary,
        secondary: secondary,
        error: alert,
        surface: _lightCard,
      ),
      cardTheme: CardThemeData(
        color: _lightCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _lightCard,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 18,
          color: clinicalPrimary,
          letterSpacing: 1,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: _lightCard,
        selectedItemColor: secondary,
        unselectedItemColor: Color(0xFF9DAEC0),
        type: BottomNavigationBarType.fixed,
        elevation: 4,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? secondary : Colors.grey,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? secondary.withValues(alpha: 0.3)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}
