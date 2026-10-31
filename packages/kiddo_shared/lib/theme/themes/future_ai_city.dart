// Future AI City theme tokens
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/theme_tokens.dart';

final ThemeTokens futureAICityTokens = ThemeTokens(
  primaryAccent: Color(0xFF00FFD1),
  secondaryAccent: Color(0xFF8B5CF6),
  bgGradientStart: Color(0xFF06070F),
  bgGradientEnd: Color(0xFF0F172A),
  glassSurface: Color(0xFF1E293B),
  glassBorder: Color(0x3300FFD1),
  textPrimary: Color(0xFFF8FAFC),
  textSecondary: Color(0xB3CBD5E1),
);

class FutureAICityMeta {
  static const String mascot = 'assets/illustrations/ai_city/mascot.png';
  static const String backgroundLottie =
      'assets/lottie/themes/ai_city/dashboard.json';
  static const Color particleColor = Color(0xFF7CFFF4);
  static const Gradient ambientGradient = LinearGradient(
    colors: [Color(0xFF06070F), Color(0xFF0F172A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
