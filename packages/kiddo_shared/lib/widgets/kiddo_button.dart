import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

enum KiddoButtonVariant { primary, secondary, outlined, text }

class KiddoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final KiddoButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  const KiddoButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = KiddoButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: KidTokens.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: KidTokens.space2),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final colorScheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(KidTokens.radiusFull);

    Widget button;
    switch (variant) {
      case KiddoButtonVariant.primary:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            padding: const EdgeInsets.symmetric(horizontal: KidTokens.space6),
            minimumSize: const Size(KidTokens.space12, KidTokens.space12),
            shape: RoundedRectangleBorder(borderRadius: radius),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          child: child,
        );
      case KiddoButtonVariant.secondary:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: KidTokens.surfaceSky,
            foregroundColor: KidTokens.midnight,
            padding: const EdgeInsets.symmetric(horizontal: KidTokens.space6),
            minimumSize: const Size(KidTokens.space12, KidTokens.space12),
            shape: RoundedRectangleBorder(borderRadius: radius),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          child: child,
        );
      case KiddoButtonVariant.outlined:
        button = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.onSurface,
            padding: const EdgeInsets.symmetric(horizontal: KidTokens.space6),
            minimumSize: const Size(KidTokens.space12, KidTokens.space12),
            shape: RoundedRectangleBorder(borderRadius: radius),
            side: const BorderSide(color: KidTokens.border),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          child: child,
        );
      case KiddoButtonVariant.text:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: const Size(KidTokens.space12, KidTokens.space12),
            padding: const EdgeInsets.symmetric(horizontal: KidTokens.space4),
          ),
          child: child,
        );
    }

    if (fullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
