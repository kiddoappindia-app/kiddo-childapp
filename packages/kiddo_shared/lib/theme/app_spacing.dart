import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Compatibility spacing names backed by the generated Quest Atlas scale.
///
/// Older settings/auth screens use these names directly; values now come from
/// [KidTokens] so the app has one spacing and radius source.
class AppSpacing {
  AppSpacing._();

  static const double xxs = KidTokens.space1;
  static const double xs = KidTokens.space1;
  static const double sm = KidTokens.space2;
  static const double md = KidTokens.space3;
  static const double lg = KidTokens.space4;
  static const double xl = KidTokens.space5;
  static const double xxl = KidTokens.space6;
  static const double xxxl = KidTokens.space8;
  static const double xxxxl = KidTokens.space10;
  static const double section = KidTokens.space12;

  // Standard padding for screens
  static const double screenH = KidTokens.space4;
  static const double screenV = KidTokens.space5;

  // Border radius, aligned with the generated token scale.
  static const double radiusSm = KidTokens.radiusSm;
  static const double radiusMd = KidTokens.radiusMd;
  static const double radiusLg = KidTokens.radiusLg;
  static const double radiusXl = KidTokens.radiusXl;
  static const double radiusFull = KidTokens.radiusFull;
}
