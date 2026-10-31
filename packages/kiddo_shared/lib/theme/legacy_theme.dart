import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/quest_atlas_theme.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Legacy names retained for older game screens, now backed by Quest Atlas.
class KidDoLegacyTheme {
  KidDoLegacyTheme._();

  static const Color primary = KidTokens.sky;
  static const Color primaryDark = KidTokens.sky700;
  static const Color primaryLight = KidTokens.sky100;
  static const Color secondary = KidTokens.midnight700;
  static const Color secondaryDark = KidTokens.midnight900;
  static const Color accent = KidTokens.marigold;
  static const Color success = KidTokens.leaf;
  static const Color error = KidTokens.coral;
  static const Color warning = KidTokens.marigold;

  static const Color background = KidTokens.background;
  static const Color surface = KidTokens.card;
  static const Color surfaceVariant = KidTokens.muted;

  static const Color textPrimary = KidTokens.midnight;
  static const Color textSecondary = KidTokens.inkMuted;
  static const Color textTertiary = KidTokens.inkMuted;
  static const Color textLight = KidTokens.inkMuted;

  static const Color border = KidTokens.border;
  static const Color borderLight = KidTokens.cloud200;
  static const Color glassmorphismBg = KidTokens.card;

  static const Color gradientStart = KidTokens.background;
  static const Color gradientMiddle = KidTokens.cloud200;
  static const Color gradientEnd = KidTokens.surfaceSky;

  static const Color parentGradientStart = KidTokens.background;
  static const Color parentGradientMiddle = KidTokens.cloud200;
  static const Color parentGradientEnd = KidTokens.surfaceSky;

  static const double radiusSmall = KidTokens.radiusSm;
  static const double radiusMedium = KidTokens.radiusMd;
  static const double radiusLarge = KidTokens.radiusLg;
  static const double radiusXLarge = KidTokens.radiusXl;

  static ThemeData get lightTheme => QuestAtlasTheme.lightTheme;
}

class KidDoGradients {
  KidDoGradients._();

  static const LinearGradient splash = LinearGradient(
    colors: [KidTokens.background, KidTokens.surfaceSky, KidTokens.cloud],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient parent = LinearGradient(
    colors: [KidTokens.background, KidTokens.cloud200, KidTokens.surfaceSky],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primary = LinearGradient(
    colors: [KidTokens.sky, KidTokens.leaf],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondary = LinearGradient(
    colors: [KidTokens.midnight, KidTokens.midnight700],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
