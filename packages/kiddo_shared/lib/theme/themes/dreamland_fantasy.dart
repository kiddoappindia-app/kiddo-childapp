// Dreamland Fantasy theme tokens
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/theme_tokens.dart';

final ThemeTokens dreamlandFantasyTokens = ThemeTokens(
  primaryAccent: Color(0xFFC084FC),
  secondaryAccent: Color(0xFFFDE047),
  bgGradientStart: Color(0xFF1B143D),
  bgGradientEnd: Color(0xFF3B2973),
  glassSurface: Color(0xFF2B1F5A),
  glassBorder: Color(0x33D8B4FE),
  textPrimary: Color(0xFFFAF5FF),
  textSecondary: Color(0xB3E9D5FF),
);

class DreamlandFantasyMeta {
  static const String mascot = 'assets/illustrations/dreamland/mascot.png';
  static const String backgroundLottie =
      'assets/lottie/themes/dreamland/dashboard.json';
  static const Color particleColor = Color(0xFFB48BFF);
  static const Gradient ambientGradient = LinearGradient(
    colors: [Color(0xFF1B143D), Color(0xFF3B2973)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
