// Jungle Adventure theme tokens
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/theme_tokens.dart';

final ThemeTokens jungleAdventureTokens = ThemeTokens(
  primaryAccent: Color(0xFF10B981),
  secondaryAccent: Color(0xFFF59E0B),
  bgGradientStart: Color(0xFF064E3B),
  bgGradientEnd: Color(0xFF065F46),
  glassSurface: Color(0xFF022C22),
  glassBorder: Color(0x3310B981),
  textPrimary: Color(0xFFECFDF5),
  textSecondary: Color(0xB3A7F3D0),
);

class JungleAdventureMeta {
  static const String mascot = 'assets/illustrations/jungle/mascot.png';
  static const String backgroundLottie =
      'assets/lottie/themes/jungle/dashboard.json';
  static const Color particleColor = Color(0xFF74C69D);
  static const Gradient ambientGradient = LinearGradient(
    colors: [Color(0xFFDFF5E6), Color(0xFFBEE6C9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
