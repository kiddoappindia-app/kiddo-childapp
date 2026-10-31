import 'package:flutter/material.dart';

class ThemeTokens {
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color bgGradientStart;
  final Color bgGradientEnd;
  final Color glassSurface;
  final Color glassBorder;
  final Color textPrimary;
  final Color textSecondary;

  const ThemeTokens({
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.bgGradientStart,
    required this.bgGradientEnd,
    required this.glassSurface,
    required this.glassBorder,
    required this.textPrimary,
    required this.textSecondary,
  });

  Color get accent => primaryAccent;
  Color get background => bgGradientStart;
  Color get surface => glassSurface;
}
