// Ocean Discovery theme tokens
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/theme_tokens.dart';

final ThemeTokens oceanDiscoveryTokens = ThemeTokens(
  primaryAccent: Color(0xFF14B8A6),
  secondaryAccent: Color(0xFFFB7185),
  bgGradientStart: Color(0xFF1E3A8A),
  bgGradientEnd: Color(0xFF0F172A),
  glassSurface: Color(0xFF172554),
  glassBorder: Color(0x3338BDF8),
  textPrimary: Color(0xFFF0FDF4),
  textSecondary: Color(0xB3BAE6FD),
);

class OceanDiscoveryMeta {
  static const String mascot = 'assets/illustrations/ocean/mascot.png';
  static const String backgroundLottie =
      'assets/lottie/themes/ocean/dashboard.json';
  static const Color particleColor = Color(0xFF76E7FF);
  static const Gradient ambientGradient = LinearGradient(
    colors: [Color(0xFF012B40), Color(0xFF034A6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
