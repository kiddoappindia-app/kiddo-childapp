import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/app_colors.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';

enum ShadcnButtonVariant { primary, secondary, outline, ghost, destructive }

class ShadcnButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ShadcnButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool loading;
  final double? width;
  final double height;
  final EdgeInsets? padding;

  const ShadcnButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ShadcnButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.loading = false,
    this.width,
    this.height = 48,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || loading;
    final effectiveOnPressed = loading || onPressed == null ? null : onPressed;

    Color bgColor;
    Color textColor;
    Color borderColor;
    Color splashColor;

    switch (variant) {
      case ShadcnButtonVariant.primary:
        bgColor = AppColors.primary;
        textColor = AppColors.textInverse;
        borderColor = Colors.transparent;
        splashColor = AppColors.primaryDark;
      case ShadcnButtonVariant.secondary:
        bgColor = AppColors.primaryBg;
        textColor = AppColors.primaryDark;
        borderColor = Colors.transparent;
        splashColor = AppColors.primaryBg;
      case ShadcnButtonVariant.outline:
        bgColor = Colors.transparent;
        textColor = AppColors.textPrimary;
        borderColor = AppColors.border;
        splashColor = AppColors.borderLight;
      case ShadcnButtonVariant.ghost:
        bgColor = Colors.transparent;
        textColor = AppColors.textSecondary;
        borderColor = Colors.transparent;
        splashColor = AppColors.borderLight;
      case ShadcnButtonVariant.destructive:
        bgColor = AppColors.error;
        textColor = AppColors.textInverse;
        borderColor = Colors.transparent;
        splashColor = AppColors.error;
    }

    if (isDisabled) {
      bgColor = bgColor.withValues(alpha: 0.4);
      textColor = textColor.withValues(alpha: 0.5);
    }

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: effectiveOnPressed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          splashColor: splashColor.withValues(alpha: 0.2),
          highlightColor: splashColor.withValues(alpha: 0.1),
          child: Ink(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: borderColor),
            ),
            padding:
                padding ??
                EdgeInsets.symmetric(
                  horizontal: variant == ShadcnButtonVariant.ghost
                      ? AppSpacing.md
                      : AppSpacing.xl,
                  vertical: AppSpacing.md,
                ),
            child: Row(
              mainAxisSize: width != null ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: textColor,
                    ),
                  )
                else if (leadingIcon != null) ...[
                  Icon(leadingIcon, size: 18, color: textColor),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  loading ? 'Please wait...' : text,
                  style: AppTypography.buttonMedium.copyWith(color: textColor),
                  overflow: TextOverflow.ellipsis,
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Icon(trailingIcon, size: 18, color: textColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShadcnIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  const ShadcnIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Icon(
            icon,
            size: size,
            color: color ?? AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
