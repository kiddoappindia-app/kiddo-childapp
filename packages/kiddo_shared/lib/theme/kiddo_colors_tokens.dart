import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiddo_shared/theme/app_colors.dart';

class KidDoColors {
  // Parent Base (Trust/Calm)
  static const Color indigo900 = Color(0xFF312E81);
  static const Color indigo600 = AppColors.primary;
  static const Color indigo500 = Color(0xFF6366F1);
  static const Color indigo100 = Color(0xFFE0E7FF);

  // Success / Growth
  static const Color emerald600 = Color(0xFF059669);
  static const Color emerald500 = AppColors.success;
  static const Color emerald100 = AppColors.successBg;

  // Rewards / Energy
  static const Color amber500 = AppColors.warning;
  static const Color amber300 = Color(0xFFFCD34D);
  static const Color amber100 = AppColors.warningBg;

  // Child-focused Actions / Warmth
  static const Color coral500 = AppColors.accent;

  // Backgrounds & Surfaces
  static const Color background = AppColors.bg;
  static const Color surface = AppColors.surface;
  static const Color glassSurface = Color(0x66FFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textInverse = AppColors.textInverse;
}

class KidDoTypography {
  static TextStyle get displayLarge => GoogleFonts.outfit(
    fontSize: 48,
    fontWeight: FontWeight.w900,
    letterSpacing: -1.5,
    color: KidDoColors.textPrimary,
  );

  static TextStyle get displayMedium => GoogleFonts.outfit(
    fontSize: 40,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    color: KidDoColors.textPrimary,
  );

  static TextStyle get h1 => GoogleFonts.outfit(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    color: KidDoColors.textPrimary,
  );

  static TextStyle get h2 => GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: KidDoColors.textPrimary,
  );

  static TextStyle get h3 => GoogleFonts.outfit(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: KidDoColors.textPrimary,
  );

  static TextStyle get bodyLarge => GoogleFonts.quicksand(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: KidDoColors.textPrimary,
  );

  static TextStyle get bodyMedium => GoogleFonts.quicksand(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: KidDoColors.textSecondary,
  );

  static TextStyle get caption => GoogleFonts.quicksand(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.0,
    color: KidDoColors.textSecondary,
  );
}

class KidDoSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 16.0;
  static const double md = 24.0;
  static const double lg = 32.0;
  static const double xl = 48.0;
  static const double xxl = 64.0;
}

class KidDoShadows {
  static const List<BoxShadow> level1 = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 10), blurRadius: 30),
  ];

  static const List<BoxShadow> level2 = [
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 20), blurRadius: 40),
  ];
}
