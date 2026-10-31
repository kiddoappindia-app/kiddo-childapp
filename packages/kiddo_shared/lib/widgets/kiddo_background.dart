import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
export 'package:kiddo_shared/widgets/elevated_compat.dart';

/// Cloud-backed canvas used by older child screens.
///
/// The Quest Atlas shell is light; the previous dark gradient/orb version was
/// removed so any screen that still wraps itself in this widget lands on the
/// Cloud background with token accents.
class KidDoBackground extends StatelessWidget {
  final Widget child;

  const KidDoBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: KidTokens.background,
      child: Stack(
        children: [
          Positioned(
            top: -140,
            right: -110,
            child: _Glow(
              size: 320,
              color: KidTokens.sky.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            bottom: -160,
            left: -120,
            child: _Glow(
              size: 340,
              color: KidTokens.marigold.withValues(alpha: 0.12),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [color, color.withValues(alpha: 0.0)],
            ),
          ),
        ),
      ),
    );
  }
}
