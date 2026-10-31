// Cosmic Explorer theme tokens
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/theme_tokens.dart';

final ThemeTokens cosmicExplorerTokens = ThemeTokens(
  primaryAccent: Color(0xFF00E5FF),
  secondaryAccent: Color(0xFFFF007F),
  bgGradientStart: Color(0xFF0B0720),
  bgGradientEnd: Color(0xFF1E103C),
  glassSurface: Color(0xFF19133B),
  glassBorder: Color(0x33FFFFFF),
  textPrimary: Color(0xFFFFFFFF),
  textSecondary: Color(0xB3FFFFFF),
);

// Extra theme metadata
class CosmicExplorerMeta {
  static const String mascot = 'assets/illustrations/cosmic/mascot.png';
  static const String backgroundLottie =
      'assets/lottie/themes/cosmic/dashboard.json';
  static const Color particleColor = Color(0xFF9B8CFF);
  static const Gradient ambientGradient = LinearGradient(
    colors: [Color(0xFF0B0720), Color(0xFF12203A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
