import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Compatibility aliases for older child screens.
///
/// Every value now resolves to the generated Quest Atlas tokens so legacy
/// widgets can keep compiling without carrying a second palette.
class AppColors {
  AppColors._();

  // Primary
  static const Color primary = KidTokens.midnight;
  static const Color primaryLight = KidTokens.sky;
  static const Color primaryDark = KidTokens.midnight700;
  static const Color primaryBg = KidTokens.surfaceSky;

  // Neutral scale
  static const Color white = KidTokens.card;
  static const Color bg = KidTokens.background;
  static const Color surface = KidTokens.card;
  static const Color border = KidTokens.border;
  static const Color borderLight = KidTokens.cloud200;

  // Text
  static const Color textPrimary = KidTokens.midnight;
  static const Color textSecondary = KidTokens.inkMuted;
  static const Color textTertiary = KidTokens.inkMuted;
  static const Color textInverse = KidTokens.white;

  // Semantic
  static const Color success = KidTokens.leaf;
  static const Color successBg = KidTokens.surfaceLeaf;
  static const Color warning = KidTokens.marigold;
  static const Color warningBg = KidTokens.surfaceMarigold;
  static const Color error = KidTokens.coral;
  static const Color errorBg = KidTokens.surfaceCoral;
  static const Color info = KidTokens.sky;
  static const Color infoBg = KidTokens.surfaceSky;

  // Accent
  static const Color accent = KidTokens.marigold;
  static const Color accentLight = KidTokens.marigold;
  static const Color accentBg = KidTokens.surfaceMarigold;

  // Overlay
  static final Color overlay = KidTokens.midnight.withValues(alpha: 0.4);
  static const Color shimmer = KidTokens.cloud200;
}
