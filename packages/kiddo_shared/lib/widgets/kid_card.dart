import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class KidCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double? height;
  final Color? tintColor;

  const KidCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.height,
    this.tintColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      height: height,
      margin: margin ?? EdgeInsets.zero,
      padding: padding ?? const EdgeInsets.all(KidTokens.space4),
      decoration: BoxDecoration(
        color: tintColor?.withValues(alpha: 0.35) ?? KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.border),
        boxShadow: KidTokens.shadowSm,
      ),
      child: child,
    );

    if (onTap != null) {
      card = Semantics(
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(KidTokens.radiusXl),
            child: card,
          ),
        ),
      );
    }

    return card;
  }
}
