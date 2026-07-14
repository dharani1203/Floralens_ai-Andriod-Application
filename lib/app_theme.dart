// lib/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Forest Neon Palette ────────────────────────────────────────────────
  static const Color bg            = Color(0xFF0A130A);
  static const Color bgCard        = Color(0xFF111C11);
  static const Color bgCard2       = Color(0xFF162016);
  static const Color neonGreen     = Color(0xFF39FF6A);
  static const Color neonLime      = Color(0xFFB8FF4A);
  static const Color neonAmber     = Color(0xFFFFD93D);
  static const Color neonCyan      = Color(0xFF00FFD1);
  static const Color textPrimary   = Color(0xFFF0FFF0);
  static const Color textSecondary = Color(0xFF8FB88F);
  static const Color divider       = Color(0xFF1E2E1E);
  static const Color errorRed      = Color(0xFFFF5C5C);

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: neonGreen,
        secondary: neonAmber,
        surface: bgCard,
        error: errorRed,
      ),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: neonGreen),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgCard2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF1E3A1E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: neonGreen, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: errorRed, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
        labelStyle: const TextStyle(color: textSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: neonGreen,
          foregroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          minimumSize: const Size.fromHeight(52),
        ),
      ),
      // Flutter 3.27+: CardTheme → CardThemeData
      cardTheme: CardThemeData(
        color: bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF1E3A1E), width: 1),
        ),
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: bgCard,
        contentTextStyle: const TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(
        color: divider,
        space: 1,
        thickness: 1,
      ),
      // Flutter 3.27+: DialogTheme → DialogThemeData
      dialogTheme: DialogThemeData(
        backgroundColor: bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titleTextStyle: GoogleFonts.spaceGrotesk(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: textSecondary,
          fontSize: 14,
          height: 1.5,
        ),
      ),
    );
  }
}

// ── Top-level helper ────────────────────────────────────────────────────────
/// Returns a [BoxDecoration] with a glowing neon border and soft shadow.
BoxDecoration glowDecoration({
  Color glowColor = AppTheme.neonGreen,
  double radius = 18,
  Color bgColor = AppTheme.bgCard,
}) {
  return BoxDecoration(
    color: bgColor,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: Color.fromARGB(
        70,
        glowColor.red,
        glowColor.green,
        glowColor.blue,
      ),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Color.fromARGB(
          25,
          glowColor.red,
          glowColor.green,
          glowColor.blue,
        ),
        blurRadius: 20,
        spreadRadius: 0,
      ),
    ],
  );
}
