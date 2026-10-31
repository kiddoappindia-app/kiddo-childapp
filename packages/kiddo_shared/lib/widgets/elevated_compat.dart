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
    return MotionButton(
      onPressed: onPressed,
      child: child ?? const SizedBox.shrink(),
    );
  }
}
