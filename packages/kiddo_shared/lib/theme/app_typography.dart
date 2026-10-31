import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Legacy typography names backed by the Quest Atlas token families.
///
/// Older screens call these getters directly, so keeping the API but pointing
/// it at Bricolage Grotesque / Nunito Sans brings them onto the same type
/// system as the redesigned dashboard.
class AppTypography {
  AppTypography._();

  static const TextStyle displayLarge = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSize4xl,
    fontWeight: FontWeight.w800,
    letterSpacing: KidTokens.fontSize4xl * KidTokens.trackingTight,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightTight,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSize3xl,
    fontWeight: FontWeight.w800,
    letterSpacing: KidTokens.fontSize3xl * KidTokens.trackingTight,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightTight,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSize2xl,
    fontWeight: FontWeight.w700,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle h1 = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSizeXl,
    fontWeight: FontWeight.w800,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSizeLg,
    fontWeight: FontWeight.w700,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSizeBase,
    fontWeight: FontWeight.w700,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle h4 = TextStyle(
    fontFamily: KidTokens.fontDisplay,
    fontSize: KidTokens.fontSizeSm,
    fontWeight: FontWeight.w700,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeBase,
    fontWeight: FontWeight.w400,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightNormal,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeSm,
    fontWeight: FontWeight.w400,
    color: KidTokens.inkMuted,
    height: KidTokens.lineHeightNormal,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeXs,
    fontWeight: FontWeight.w400,
    color: KidTokens.inkMuted,
    height: KidTokens.lineHeightNormal,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeSm,
    fontWeight: FontWeight.w700,
    color: KidTokens.midnight,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeXs,
    fontWeight: FontWeight.w600,
    color: KidTokens.inkMuted,
    height: KidTokens.lineHeightSnug,
    letterSpacing: KidTokens.trackingNormal,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeXs,
    fontWeight: FontWeight.w700,
    color: KidTokens.inkMuted,
    height: KidTokens.lineHeightSnug,
    letterSpacing: KidTokens.fontSizeXs * KidTokens.trackingWide,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeXs,
    fontWeight: FontWeight.w400,
    color: KidTokens.inkMuted,
    height: KidTokens.lineHeightNormal,
  );

  static const TextStyle buttonLarge = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeBase,
    fontWeight: FontWeight.w700,
    color: KidTokens.white,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle buttonMedium = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeSm,
    fontWeight: FontWeight.w700,
    color: KidTokens.white,
    height: KidTokens.lineHeightSnug,
  );

  static const TextStyle buttonSmall = TextStyle(
    fontFamily: KidTokens.fontBody,
    fontSize: KidTokens.fontSizeXs,
    fontWeight: FontWeight.w700,
    color: KidTokens.white,
    height: KidTokens.lineHeightSnug,
  );
}
