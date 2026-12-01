import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// MED TECH Design System
/// Healthcare & Medical Technology Theme
/// Core Colour Palette:
/// - Midnight Navy: #102746
/// - Deep Teal:     #078F91
/// - Amber Gold:    #E99A27
class AppTheme {
  // ─── Primary Brand Colors ──────────────────────────────────────────────
  static const Color midnightNavy = Color(0xFF102746); // Midnight Navy #102746
  static const Color deepTeal = Color(0xFF078F91);     // Deep Teal #078F91
  static const Color amberGold = Color(0xFFE99A27);    // Amber Gold #E99A27

  // Supporting tones for Midnight Navy
  static const Color midnightNavyDark = Color(0xFF0A1C33);
  static const Color midnightNavyLight = Color(0xFF1B3D6B);
  static const Color midnightNavyWash = Color(0xFFEEF3F9);
  static const Color midnightNavyBorder = Color(0xFFCBD5E1);

  // Supporting tones for Deep Teal
  static const Color deepTealDark = Color(0xFF056C6E);
  static const Color deepTealLight = Color(0xFFE6F6F6);
  static const Color deepTealBorder = Color(0xFF99D6D7);
  static const Color deepTealBright = Color(0xFF0CA4A6);

  // Supporting tones for Amber Gold
  static const Color amberGoldLight = Color(0xFFFDF5E9);
  static const Color amberGoldBorder = Color(0xFFF7D6A8);
  static const Color amberGoldDark = Color(0xFFC77E15);
  static const Color amberGoldBright = Color(0xFFFFAE33);

  // Aliases mapped to new palette
  static const Color navyHeader = midnightNavy;
  static const Color navyHeaderLight = midnightNavyLight;
  static const Color navyDark = midnightNavyDark;

  static const Color medicalBlue = deepTeal;
  static const Color medicalBlueBright = deepTealBright;
  static const Color medicalBlueLight = deepTealLight;
  static const Color medicalBlueBorder = deepTealBorder;

  static const Color cyanAccent = deepTeal;
  static const Color cyanBright = deepTealBright;
  static const Color cyanLight = deepTealLight;
  static const Color cyanBorder = deepTealBorder;

  static const Color royalGold = amberGold;
  static const Color royalGoldLight = amberGoldLight;
  static const Color royalGoldBorder = amberGoldBorder;
  static const Color amberAccent = amberGold;

  static const Color primaryTeal = deepTeal;
  static const Color primaryTealDark = deepTealDark;
  static const Color careTeal = deepTeal;
  static const Color careTealBright = deepTealBright;
  static const Color careTealDark = deepTealDark;
  static const Color careTealDeep = deepTealDark;
  static const Color careTealLight = deepTealLight;
  static const Color careTealBorder = deepTealBorder;
  static const Color inkTeal = midnightNavy;
  static const Color medRoyalBlue = midnightNavy;
  static const Color techMedicalCyan = deepTeal;
  static const Color brandTaglineBlue = deepTeal;

  // ─── Brand Gradients ────────────────────────────────────────────────────
  static const LinearGradient brandGradient = LinearGradient(
    colors: [midnightNavy, deepTeal],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient tealGoldGradient = LinearGradient(
    colors: [deepTeal, amberGold],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient navyHeroGradient = LinearGradient(
    colors: [midnightNavyDark, midnightNavy, midnightNavyLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanGradient = LinearGradient(
    colors: [deepTeal, deepTealBright],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [amberGold, amberGoldBright],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // ─── Canvas & Surfaces ──────────────────────────────────────────────────
  static const Color lightBg = Color(0xFFF8FAFC); // Clinical Porcelain canvas
  static const Color surfaceCard = Colors.white;  // Crisp pure white card
  static const Color surfaceSoft = Color(0xFFF1F5F9); // Light Gray surface
  static const Color borderGrey = Color(0xFFE2E8F0);  // Subtle Border
  static const Color borderSubtle = Color(0xFFCBD5E1);

  // ─── Typography ────────────────────────────────────────────────────────
  static const Color darkSlate = midnightNavy;    // Primary Headings in Midnight Navy
  static const Color mutedSlate = Color(0xFF64748B); // Subtitles / Labels
  static const Color lightSlate = Color(0xFF94A3B8); // Dimmed / Captions

  // ─── Status Indicators ─────────────────────────────────────────────────
  static const Color statusSuccess = Color(0xFF10B981);
  static const Color statusSuccessLight = Color(0xFFECFDF5);
  static const Color statusWarning = amberGold;
  static const Color statusWarningLight = amberGoldLight;
  static const Color statusDanger = Color(0xFFEF4444);
  static const Color statusDangerLight = Color(0xFFFEF2F2);
  static const Color statusInfo = deepTeal;
  static const Color statusInfoLight = deepTealLight;

  // ─── Category Accents ──────────────────────────────────────────────────
  static const Color categoryBlue = midnightNavy;
  static const Color categoryTeal = deepTeal;
  static const Color categoryOrange = amberGold;
  static const Color categoryPurple = Color(0xFF6366F1);
  static const Color categoryEmerald = Color(0xFF059669);

  // ─── Login Button Styles for Whole-App Consistency ───────────────────────
  static const LinearGradient loginButtonGradient = LinearGradient(
    colors: [midnightNavy, deepTeal],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static BoxDecoration primaryButtonDecoration({
    double borderRadius = 16,
    bool disabled = false,
  }) {
    return BoxDecoration(
      gradient: disabled
          ? null
          : const LinearGradient(
              colors: [midnightNavy, deepTeal],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
      color: disabled ? const Color(0xFFCBD5E1) : null,
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: disabled
          ? null
          : [
              BoxShadow(
                color: deepTeal.withValues(alpha: 0.32),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
    );
  }

  // ─── Font Helper (Manrope everywhere) ───────────────────────────────────
  static TextStyle font({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.manrope(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // ─── Material ThemeData ────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;
    final manropeTextTheme = GoogleFonts.manropeTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: lightBg,
      primaryColor: deepTeal,
      colorScheme: ColorScheme.fromSeed(
        seedColor: deepTeal,
        primary: deepTeal,
        secondary: amberGold,
        tertiary: midnightNavy,
        surface: surfaceCard,
        error: statusDanger,
      ),
      textTheme: manropeTextTheme.copyWith(
        displayLarge: GoogleFonts.manrope(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: darkSlate,
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.manrope(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: darkSlate,
          letterSpacing: -0.5,
        ),
        displaySmall: GoogleFonts.manrope(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: darkSlate,
          letterSpacing: -0.3,
        ),
        headlineLarge: GoogleFonts.manrope(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: darkSlate,
          letterSpacing: -0.3,
        ),
        headlineMedium: GoogleFonts.manrope(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: darkSlate,
          letterSpacing: -0.2,
        ),
        headlineSmall: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: darkSlate,
        ),
        titleLarge: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: darkSlate,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: darkSlate,
        ),
        titleSmall: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: darkSlate,
        ),
        bodyLarge: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: darkSlate,
        ),
        bodyMedium: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: mutedSlate,
        ),
        bodySmall: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: mutedSlate,
        ),
        labelLarge: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
        labelMedium: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
        labelSmall: GoogleFonts.manrope(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      iconTheme: const IconThemeData(color: deepTeal, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: deepTeal, size: 22),
        actionsIconTheme: const IconThemeData(color: deepTeal, size: 22),
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: midnightNavy,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: borderGrey, width: 1.0),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderGrey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderGrey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: deepTeal, width: 1.8),
        ),
      ),
    );
  }
}
