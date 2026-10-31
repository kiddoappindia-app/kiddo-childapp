import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

enum ShadcnBadgeVariant {
  primary,
  secondary,
  success,
  warning,
  error,
  info,
  outline,
}

class ShadcnBadge extends StatelessWidget {
  final String text;
  final ShadcnBadgeVariant variant;
  final IconData? icon;
  final double fontSize;

  const ShadcnBadge({
    super.key,
    required this.text,
    this.variant = ShadcnBadgeVariant.primary,
    this.icon,
    this.fontSize = KidTokens.fontSizeXs,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    switch (variant) {
      case ShadcnBadgeVariant.primary:
        bgColor = KidTokens.surfaceSky;
        textColor = KidTokens.sky700;
      case ShadcnBadgeVariant.secondary:
        bgColor = KidTokens.cloud200;
        textColor = KidTokens.inkMuted;
      case ShadcnBadgeVariant.success:
        bgColor = KidTokens.surfaceLeaf;
        textColor = KidTokens.leaf700;
      case ShadcnBadgeVariant.warning:
        bgColor = KidTokens.surfaceMarigold;
        textColor = KidTokens.marigold700;
      case ShadcnBadgeVariant.error:
        bgColor = KidTokens.surfaceCoral;
        textColor = KidTokens.coral700;
      case ShadcnBadgeVariant.info:
        bgColor = KidTokens.surfaceSky;
        textColor = KidTokens.sky700;
      case ShadcnBadgeVariant.outline:
        bgColor = Colors.transparent;
        textColor = KidTokens.inkMuted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space2,
        vertical: KidTokens.space1,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        border: variant == ShadcnBadgeVariant.outline
            ? Border.all(color: KidTokens.border)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: textColor),
            const SizedBox(width: KidTokens.space1),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: textColor,
                letterSpacing: KidTokens.trackingNormal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
