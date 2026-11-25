// ElevatedCompat - compatibility wrapper to map existing ElevatedButton usages to MotionButton
import 'package:flutter/material.dart';
import 'package:kiddo_shared/widgets/motion_button.dart';

class ElevatedCompat extends StatelessWidget {
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final Widget? child;
  const ElevatedCompat({super.key, this.onPressed, this.style, this.child});

  @override
  Widget build(BuildContext context) {
    final states = <WidgetState>{
      if (onPressed == null) WidgetState.disabled,
    };

    final resolvedPadding = style?.padding?.resolve(states);
    final resolvedShape = style?.shape?.resolve(states);
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;

    double radius = 14.0;
    if (resolvedShape is RoundedRectangleBorder) {
      final borderRadius = resolvedShape.borderRadius.resolve(direction);
      radius = borderRadius.topLeft.x;
    }

    EdgeInsets padding =
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    if (resolvedPadding is EdgeInsets) {
      padding = resolvedPadding;
    } else if (resolvedPadding != null) {
      padding = resolvedPadding.resolve(direction);
    }

    return MotionButton(
      onPressed: onPressed,
      radius: radius,
      padding: padding,
      backgroundColor: style?.backgroundColor?.resolve(states),
      foregroundColor: style?.foregroundColor?.resolve(states),
      child: child ?? const SizedBox.shrink(),
    );
  }
}
