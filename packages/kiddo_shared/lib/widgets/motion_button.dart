// MotionButton - tactile button with press animation and adaptive shadow
import 'package:flutter/material.dart';

class MotionButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final double radius;
  final EdgeInsets padding;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const MotionButton({
    super.key,
    required this.child,
    this.onPressed,
    this.radius = 14.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  MotionButtonState createState() => MotionButtonState();
}

class MotionButtonState extends State<MotionButton>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  bool _pressed = false;

  void _onTapDown(_) {
    if (widget.onPressed == null) return;
    setState(() {
      _scale = 0.96;
      _pressed = true;
    });
  }

  void _onTapUp(_) {
    if (widget.onPressed == null) return;
    setState(() {
      _scale = 1.0;
      _pressed = false;
    });
    widget.onPressed?.call();
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
      _pressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = widget.onPressed != null;
    final background = widget.backgroundColor ?? scheme.primary;
    final foreground = widget.foregroundColor ?? scheme.onPrimary;

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 120),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..scaleByDouble(_scale, _scale, _scale, 1.0),
        decoration: BoxDecoration(
          color: enabled ? background : background.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: _pressed
              ? [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 14,
                    offset: Offset(0, 6),
                  ),
                ],
        ),
        padding: widget.padding,
        child: Center(
          child: DefaultTextStyle.merge(
            style: TextStyle(color: foreground),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
