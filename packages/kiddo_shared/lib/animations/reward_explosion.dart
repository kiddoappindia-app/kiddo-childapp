// RewardExplosion - lightweight confetti system (frame-friendly)
import 'package:flutter/material.dart';
import 'dart:math' as math;

class RewardExplosion extends StatefulWidget {
  final bool active;
  final Duration duration;
  final int particles;
  const RewardExplosion({super.key, this.active = false, this.duration = const Duration(milliseconds: 900), this.particles = 24});

  @override
  RewardExplosionState createState() => RewardExplosionState();
}

class RewardExplosionState extends State<RewardExplosion> with SingleTickerProviderStateMixin {
  late final AnimationController _ctr;

  @override
  void initState() {
    super.initState();
    _ctr = AnimationController(vsync: this, duration: widget.duration);
    if (widget.active) _ctr.forward();
  }

  @override
  void didUpdateWidget(covariant RewardExplosion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_ctr.isAnimating) {
      _ctr.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _ctr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctr,
        builder: (context, _) {
          if (!widget.active && !_ctr.isAnimating && _ctr.value == 0) {
            return const SizedBox.shrink();
          }
          return CustomPaint(
            painter: _ConfettiPainter(progress: _ctr.value, count: widget.particles, themeAccent: Theme.of(context).colorScheme.secondary),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double progress;
  final int count;
  final Color themeAccent;
  final math.Random _rng = math.Random(42);
  _ConfettiPainter({required this.progress, required this.count, required this.themeAccent});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (int i = 0; i < count; i++) {
      final angle = (i * 2 * math.pi / count) + progress * 4.0;
      final distance = (size.shortestSide * 0.4) * Curves.easeOut.transform(progress);
      final x = size.width / 2 + math.cos(angle) * distance;
      final y = size.height / 2 + math.sin(angle) * distance + progress * size.height * 0.1;

      final hue = (_rng.nextDouble() * 360).toInt();
      paint.color = HSVColor.fromAHSV(1.0, hue.toDouble(), 0.7, 0.9).toColor();
      final rect = Rect.fromCenter(center: Offset(x, y), width: 6.0, height: 8.0);
      final r = RRect.fromRectAndRadius(rect, Radius.circular(2));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle + progress * 6.28);
      canvas.translate(-x, -y);
      canvas.drawRRect(r, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => oldDelegate.progress != progress || oldDelegate.count != count;
}
