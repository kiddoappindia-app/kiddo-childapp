import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/kid_design_tokens.dart';

enum BadgeSize { sm, md, lg }

class KidBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final BadgeSize size;

  const KidBadge({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.size = BadgeSize.sm,
  });

  @override
  Widget build(BuildContext context) {
    final hPad = size == BadgeSize.sm
        ? KidDesignTokens.spaceSm(context)
        : KidDesignTokens.spaceMd(context);
    final vPad = size == BadgeSize.sm
        ? KidDesignTokens.spaceXxs(context)
        : KidDesignTokens.spaceXs(context);
    final iconSize = size == BadgeSize.sm
        ? KidDesignTokens.iconSm(context)
        : KidDesignTokens.iconMd(context);
    final textStyle = size == BadgeSize.sm
        ? KidTypography.labelSmall(context)
        : KidTypography.labelLarge(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: vPad),
      decoration: BoxDecoration(
        color: (color ?? Colors.white).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(KidDesignTokens.radiusSm(context)),
        border: Border.all(
          color: (color ?? Colors.white).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: color ?? Colors.white),
            SizedBox(width: KidDesignTokens.spaceXxs(context)),
          ],
          Text(label, style: textStyle.copyWith(color: color ?? Colors.white)),
        ],
      ),
    );
  }
}
