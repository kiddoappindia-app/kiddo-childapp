import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Fabric tones for the plush avatar.
///
/// Shading is deliberately flat: one shade and one tint per material, blended
/// into strips rather than gradients, so the character reads as sewn fabric
/// instead of a glossy render.
class PlushPalette {
  const PlushPalette._();

  static const Color oat = Color(0xFFF4E7D3);
  static const Color linen = Color(0xFFEADCC8);
  static const Color sage = Color(0xFFA8C3A0);
  static const Color rose = Color(0xFFF2B8B5);
  static const Color denim = Color(0xFF6E8FB5);
  static const Color cocoa = Color(0xFF8B5A2B);

  static Color shade(Color color) =>
      Color.lerp(color, KidTokens.midnight, 0.12)!;

  static Color tint(Color color) => Color.lerp(color, KidTokens.white, 0.08)!;

  static Color edge(Color color) =>
      Color.lerp(color, KidTokens.midnight, 0.22)!;
}
