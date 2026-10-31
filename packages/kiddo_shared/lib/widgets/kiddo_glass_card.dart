import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
export 'package:kiddo_shared/widgets/elevated_compat.dart';

class KidDoGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;

  const KidDoGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KidTokens.space4),
    this.borderRadius = KidTokens.radiusXl,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: color ?? KidTokens.card,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: KidTokens.border),
            boxShadow: KidTokens.shadowSm,
          ),
          child: child,
        ),
      ),
    );
  }
}
