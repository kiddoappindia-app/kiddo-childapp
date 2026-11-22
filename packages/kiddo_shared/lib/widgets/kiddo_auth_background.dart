import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colour direction for [KiddoAuthBackground].
enum KiddoAuthPalette { parent, child }

/// Animated backdrop for the auth screens: a soft gradient wash, slowly
/// drifting brand blobs and a field of floating particles.
///
/// One [AnimationController] drives everything (the painter repaints through
/// [CustomPainter.repaint]) so the cost stays close to a static background.
/// When the platform asks for reduced animations a calm, static frame is
/// rendered instead.
class KiddoAuthBackground extends StatefulWidget {
  const KiddoAuthBackground({
    super.key,
    required this.child,
    this.palette = KiddoAuthPalette.parent,
    this.particleCount = 22,
  });

  final Widget child;
  final KiddoAuthPalette palette;
  final int particleCount;

  @override
  State<KiddoAuthBackground> createState() => _KiddoAuthBackgroundState();
}

class _KiddoAuthBackgroundState extends State<KiddoAuthBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _AuthPaletteColors.of(widget.palette);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.background,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _AuthBackdropPainter(
                  animation: _controller,
                  blobColors: palette.blobs,
                  particleColor: palette.particle,
                  particleCount: widget.particleCount,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

/// Brand mark used by the auth screens: the app icon in a soft white card so
/// it reads as a logo on any background.
class KiddoAuthLogo extends StatelessWidget {
  const KiddoAuthLogo({
    super.key,
    this.size = 84,
    this.asset,
    this.backgroundColor = Colors.white,
    this.borderColor,
    this.glowColor,
    this.paddingFactor = 0.12,
  });

  final double size;
  final String? asset;
  final Color backgroundColor;
  final Color? borderColor;
  final Color? glowColor;
  final double paddingFactor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * paddingFactor),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: borderColor == null ? null : Border.all(color: borderColor!),
        boxShadow: [
          if (glowColor != null)
            BoxShadow(
              color: glowColor!,
              blurRadius: size * 0.45,
              spreadRadius: size * 0.02,
            ),
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.12),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.2),
        child: Image.asset(
          asset ?? 'assets/branding/app_icon.png',
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

class _AuthPaletteColors {
  const _AuthPaletteColors({
    required this.background,
    required this.blobs,
    required this.particle,
  });

  final List<Color> background;
  final List<Color> blobs;
  final Color particle;

  static _AuthPaletteColors of(KiddoAuthPalette palette) {
    switch (palette) {
      case KiddoAuthPalette.parent:
        return const _AuthPaletteColors(
          background: [Color(0xFFF8FAFC), Color(0xFFEEF2FF), Color(0xFFF8FAFC)],
          blobs: [Color(0xFF4F46E5), Color(0xFFFF7F50), Color(0xFF3B82F6)],
          particle: Color(0xFF4F46E5),
        );
      case KiddoAuthPalette.child:
        return const _AuthPaletteColors(
          background: [Color(0xFF050A24), Color(0xFF0A1442), Color(0xFF190B3A)],
          blobs: [Color(0xFF22D3EE), Color(0xFF8B5CF6), Color(0xFFF59E0B)],
          particle: Color(0xFFFDE68A),
        );
    }
  }
}

class _AuthBackdropPainter extends CustomPainter {
  _AuthBackdropPainter({
    required this.animation,
    required this.blobColors,
    required this.particleColor,
    required this.particleCount,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final List<Color> blobColors;
  final Color particleColor;
  final int particleCount;

  late final List<_Particle> _particles = List.generate(
    particleCount,
    (_) => _Particle.random(_random),
  );
  final math.Random _random = math.Random(7);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final t = animation.value * 2 * math.pi;
    final shortest = size.shortestSide;

    for (var i = 0; i < blobColors.length; i++) {
      final phase = i * 2.1;
      final center = Offset(
        size.width * (0.2 + 0.3 * (i % 3)) +
            math.sin(t + phase) * size.width * 0.07,
        size.height * (0.18 + 0.26 * ((i + 1) % 2)) +
            math.cos(t * 0.8 + phase) * size.height * 0.06,
      );
      final radius = shortest * (0.45 + 0.07 * i);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            blobColors[i].withValues(alpha: 0.30),
            blobColors[i].withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (final p in _particles) {
      final progress = (p.seed + animation.value * p.speed) % 1;
      final y = size.height * (1.06 - progress * 1.12);
      final x =
          size.width * p.x +
          math.sin(t * p.swaySpeed + p.phase) * p.sway * size.width;
      final fade = 1 - (progress * 2 - 1).abs();
      particlePaint.color = particleColor.withValues(
        alpha: (p.alpha * (0.2 + 0.7 * fade)).clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(x, y), p.radius, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AuthBackdropPainter oldDelegate) =>
      oldDelegate.particleColor != particleColor ||
      oldDelegate.particleCount != particleCount ||
      !identical(oldDelegate.blobColors, blobColors);
}

class _Particle {
  const _Particle({
    required this.x,
    required this.seed,
    required this.speed,
    required this.sway,
    required this.swaySpeed,
    required this.phase,
    required this.radius,
    required this.alpha,
  });

  final double x;
  final double seed;
  final double speed;
  final double sway;
  final double swaySpeed;
  final double phase;
  final double radius;
  final double alpha;

  factory _Particle.random(math.Random random) {
    return _Particle(
      x: random.nextDouble(),
      seed: random.nextDouble(),
      speed: 0.06 + random.nextDouble() * 0.12,
      sway: 0.01 + random.nextDouble() * 0.03,
      swaySpeed: 0.5 + random.nextDouble() * 1.5,
      phase: random.nextDouble() * math.pi * 2,
      radius: 1.6 + random.nextDouble() * 2.8,
      alpha: 0.25 + random.nextDouble() * 0.55,
    );
  }
}
