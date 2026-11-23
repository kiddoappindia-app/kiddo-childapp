import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_palette.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_parts.dart';

enum PlushExpression { smile, joy, surprise, sad, sleepy, thinking }

enum PlushPose { idle, wave, celebrate, listen, think, sleep }

/// Paints the plush character on a fixed 240 x 280 design canvas.
///
/// All geometry is expressed in design units and cached, then scaled once in
/// [paint], so the stage and a 32 px tile share the same shapes.
class PlushPainter extends CustomPainter {
  PlushPainter({
    required this.look,
    this.expression = PlushExpression.smile,
    this.pose = PlushPose.idle,
    this.gaze = Offset.zero,
    this.mouthOpen = 0,
    this.blink = 0,
    this.breath = 0,
    this.sway = 0,
    this.focus = PlushFocus.full,
  });

  final PlushLook look;
  final PlushExpression expression;
  final PlushPose pose;
  final Offset gaze;
  final double mouthOpen;
  final double blink;
  final double breath;
  final double sway;
  final PlushFocus focus;

  static final Map<String, Path> _cache = {};

  Path _cached(String key, Path Function() build) =>
      _cache.putIfAbsent(key, build);

  Color get _skin => look.skin;
  Color get _skinEdge => PlushPalette.edge(_skin);
  Color get _hair => look.hairColor;
  Color get _hairEdge => PlushPalette.edge(_hair);
  Color get _fabric => look.top.fabric;
  Color get _fabricEdge => PlushPalette.edge(_fabric);

  Paint _hairFill() => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Color.lerp(_hair, KidTokens.white, 0.16)!,
        _hair,
        PlushPalette.shade(_hair),
      ],
      stops: const [0, 0.45, 1],
    ).createShader(const Rect.fromLTWH(0, 0, 240, 280))
    ..isAntiAlias = true;

  Paint _fabricFill() => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        PlushPalette.tint(_fabric),
        _fabric,
        PlushPalette.shade(_fabric),
      ],
      stops: const [0, 0.55, 1],
    ).createShader(const Rect.fromLTWH(0, 0, 240, 280))
    ..isAntiAlias = true;

  Paint _fill(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final crop = focus.rect;
    final scale = math.min(size.width / crop.width, size.height / crop.height);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    canvas.translate(-crop.center.dx, -crop.center.dy);

    _drawShadow(canvas);
    _drawEffect(canvas);
    _drawPet(canvas);
    _drawBack(canvas);
    canvas.save();
    canvas.translate(120, 36);
    canvas.rotate(sway * 0.018);
    canvas.translate(-120, -36);
    canvas.translate(sway * 1.6, 0);
    _drawHairBack(canvas);
    canvas.restore();
    _drawLegs(canvas);
    _drawShoes(canvas);

    final upper = -breath * 1.4;
    canvas.save();
    canvas.translate(0, upper);
    _drawArms(canvas);
    _drawTorso(canvas);
    _drawBottom(canvas);
    _drawNeck(canvas);
    _drawHeadGroup(canvas);
    _drawAccessory(canvas);
    canvas.restore();

    canvas.restore();
  }

  // ---------------------------------------------------------------------------
  // Body
  // ---------------------------------------------------------------------------

  void _drawShadow(Canvas canvas) {
    if (focus != PlushFocus.full) return;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 264), width: 116, height: 16),
      Paint()
        ..color = KidTokens.midnight.withValues(alpha: 0.10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
  }

  Path _torsoPath() => _cached('torso', () {
    final p = Path();
    p.moveTo(90, 140);
    p.cubicTo(91, 130, 104, 125, 120, 125);
    p.cubicTo(136, 125, 149, 130, 150, 140);
    p.cubicTo(152, 162, 148, 182, 154, 208);
    p.quadraticBezierTo(120, 222, 86, 208);
    p.cubicTo(92, 182, 88, 162, 90, 140);
    p.close();
    return p;
  });

  Path _headPath() => _cached('head', () {
    final p = Path();
    p.moveTo(64, 66);
    p.cubicTo(64, 34, 86, 15, 120, 15);
    p.cubicTo(154, 15, 176, 34, 176, 66);
    p.cubicTo(176, 100, 154, 126, 120, 126);
    p.cubicTo(86, 126, 64, 100, 64, 66);
    p.close();
    return p;
  });

  void _drawTorso(Canvas canvas) {
    final path = _torsoPath();
    canvas.drawPath(path, _fabricFill());
    canvas.drawPath(path, _line(_fabricEdge, 1.6));
    final sideShadow = _fabricEdge.withValues(alpha: 0.20);
    canvas.drawPath(
      Path()
        ..moveTo(90, 140)
        ..cubicTo(93, 170, 88, 196, 86, 208)
        ..quadraticBezierTo(94, 211, 98, 209)
        ..cubicTo(98, 190, 101, 160, 101, 140)
        ..close(),
      _fill(sideShadow),
    );
    canvas.drawPath(
      Path()
        ..moveTo(150, 140)
        ..cubicTo(147, 170, 152, 196, 154, 208)
        ..quadraticBezierTo(146, 211, 142, 209)
        ..cubicTo(142, 190, 139, 160, 139, 140)
        ..close(),
      _fill(sideShadow),
    );
    canvas.drawPath(
      Path()
        ..moveTo(104, 126)
        ..quadraticBezierTo(120, 139, 136, 126),
      _line(_fabricEdge.withValues(alpha: 0.55), 1.6),
    );
    _dashLine(
      canvas,
      const Offset(92, 150),
      const Offset(88, 200),
      _fabricEdge.withValues(alpha: 0.32),
      dash: 5,
      gap: 5,
    );
    _dashLine(
      canvas,
      const Offset(148, 150),
      const Offset(152, 200),
      _fabricEdge.withValues(alpha: 0.32),
      dash: 5,
      gap: 5,
    );
    _drawTopDetails(canvas);
  }

  void _drawNeck(Canvas canvas) {
    final r = RRect.fromRectAndRadius(
      const Rect.fromLTWH(110, 108, 20, 26),
      const Radius.circular(8),
    );
    canvas.drawRRect(r, _fill(PlushPalette.shade(_skin)));
    canvas.drawRRect(r, _line(_skinEdge, 1.1));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(120, 124), width: 28, height: 10),
      _fill(_skinEdge.withValues(alpha: 0.18)),
    );
  }

  void _drawLegs(Canvas canvas) {
    _drawLeg(
      canvas,
      const Offset(101, 204),
      const Offset(100, 226),
      const Offset(101, 244),
      26,
      22,
      'L',
    );
    _drawLeg(
      canvas,
      const Offset(139, 204),
      const Offset(140, 226),
      const Offset(139, 244),
      26,
      22,
      'R',
    );
  }

  void _drawLeg(
    Canvas canvas,
    Offset hip,
    Offset knee,
    Offset ankle,
    double thighWidth,
    double calfWidth,
    String side,
  ) {
    _capsule(
      canvas,
      hip,
      knee,
      thighWidth,
      _skin,
      edge: _skinEdge,
      cacheKey: 'thigh$side',
    );
    _capsule(
      canvas,
      knee,
      ankle,
      calfWidth,
      _skin,
      edge: _skinEdge,
      cacheKey: 'calf$side',
    );
    canvas.drawCircle(
      knee,
      thighWidth * 0.32,
      _fill(_skinEdge.withValues(alpha: 0.10)),
    );
    final dir = ankle - knee;
    final len = dir.distance;
    final perp = Offset(-dir.dy, dir.dx) / len * (calfWidth * 0.4);
    _dashLine(
      canvas,
      knee - perp,
      knee + perp,
      _skinEdge.withValues(alpha: 0.28),
      dash: 2.5,
      gap: 3,
    );
  }

  void _drawShoes(Canvas canvas) {
    final color = look.shoes.fabric;
    final edge = PlushPalette.edge(color);
    if (look.shoes == PlushShoeStyle.boots) {
      _capsule(
        canvas,
        const Offset(99, 226),
        const Offset(99, 242),
        28,
        color,
        edge: edge,
        cacheKey: 'bootL',
      );
      _capsule(
        canvas,
        const Offset(141, 226),
        const Offset(141, 242),
        28,
        color,
        edge: edge,
        cacheKey: 'bootR',
      );
    }
    final left = RRect.fromRectAndRadius(
      const Rect.fromLTWH(78, 236, 38, 18),
      const Radius.circular(9),
    );
    final right = RRect.fromRectAndRadius(
      const Rect.fromLTWH(124, 236, 38, 18),
      const Radius.circular(9),
    );
    canvas.drawRRect(left, _fill(color));
    canvas.drawRRect(right, _fill(color));
    canvas.drawRRect(left, _line(edge, 1.3));
    canvas.drawRRect(right, _line(edge, 1.3));
    canvas.drawLine(
      const Offset(82, 251),
      const Offset(112, 251),
      _line(edge, 2.4),
    );
    canvas.drawLine(
      const Offset(128, 251),
      const Offset(158, 251),
      _line(edge, 2.4),
    );

    switch (look.shoes) {
      case PlushShoeStyle.sandals:
        for (final x in [82.0, 128.0]) {
          canvas.drawLine(
            Offset(x, 240),
            Offset(x + 16, 248),
            _line(edge.withValues(alpha: 0.7), 2),
          );
        }
      case PlushShoeStyle.running:
        canvas.drawPath(
          Path()
            ..moveTo(82, 246)
            ..quadraticBezierTo(94, 240, 112, 246),
          _line(KidTokens.white.withValues(alpha: 0.8), 2.4),
        );
        canvas.drawPath(
          Path()
            ..moveTo(128, 246)
            ..quadraticBezierTo(140, 240, 158, 246),
          _line(KidTokens.white.withValues(alpha: 0.8), 2.4),
        );
      case PlushShoeStyle.school:
        for (final x in [92.0, 100.0, 132.0, 140.0]) {
          canvas.drawLine(
            Offset(x, 240),
            Offset(x + 5, 246),
            _line(KidTokens.white.withValues(alpha: 0.55), 1.2),
          );
        }
      default:
        break;
    }
  }

  void _drawArms(Canvas canvas) {
    final points = _armPoints();
    final long = _hasLongSleeves;
    for (var i = 0; i < 2; i++) {
      final shoulder = points[i * 3];
      final elbow = points[i * 3 + 1];
      final wrist = points[i * 3 + 2];
      final sleeveWidth = look.top == PlushTopStyle.festivalDress ? 27.0 : 24.0;
      _capsule(
        canvas,
        shoulder,
        elbow,
        sleeveWidth,
        _fabric,
        edge: _fabricEdge,
        cacheKey: 'sleeve$i${long ? 'L' : 'S'}',
      );
      if (long) {
        _capsule(
          canvas,
          elbow,
          wrist,
          22,
          _fabric,
          edge: _fabricEdge,
          cacheKey: 'sleeveLower$i',
        );
        final dir = wrist - elbow;
        final len = dir.distance;
        final perp = Offset(-dir.dy, dir.dx) / len * 9;
        _dashLine(
          canvas,
          wrist - perp,
          wrist + perp,
          _fabricEdge.withValues(alpha: 0.45),
          dash: 3,
          gap: 3,
        );
      } else {
        _capsule(
          canvas,
          elbow,
          wrist,
          20,
          _skin,
          edge: _skinEdge,
          cacheKey: 'forearm$i',
        );
        final dir = wrist - elbow;
        final len = dir.distance;
        final perp = Offset(-dir.dy, dir.dx) / len * 8;
        _dashLine(
          canvas,
          elbow - perp,
          elbow + perp,
          _fabricEdge.withValues(alpha: 0.45),
          dash: 3,
          gap: 3,
        );
      }
      _hand(canvas, wrist);
    }
  }

  void _hand(Canvas canvas, Offset wrist) {
    final thumbSide = wrist.dx < 120 ? 1.0 : -1.0;
    // Fingers behind the palm so the hand reads as a hand, not a circle.
    for (var i = -1.5; i <= 1.5; i++) {
      final x = wrist.dx + i * 4.6;
      final finger = RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 1.7, wrist.dy - 11, 3.4, 9),
        const Radius.circular(1.7),
      );
      canvas.drawRRect(finger, _fill(_skin));
      canvas.drawRRect(finger, _line(_skinEdge.withValues(alpha: 0.35), 0.7));
    }
    final palm = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: wrist + const Offset(0, 2),
        width: 19,
        height: 18,
      ),
      const Radius.circular(7),
    );
    canvas.drawRRect(palm, _fill(_skin));
    canvas.drawRRect(palm, _line(_skinEdge, 1.2));
    final thumb = wrist + Offset(thumbSide * 9, 3);
    canvas.drawCircle(thumb, 3.8, _fill(_skin));
    canvas.drawCircle(thumb, 3.8, _line(_skinEdge.withValues(alpha: 0.7), 0.8));
    canvas.drawLine(
      wrist + const Offset(-4, 8),
      wrist + const Offset(4, 8),
      _line(_skinEdge.withValues(alpha: 0.32), 1.0),
    );
  }

  bool get _hasLongSleeves {
    switch (look.top) {
      case PlushTopStyle.hoodie:
      case PlushTopStyle.denimJacket:
      case PlushTopStyle.school:
      case PlushTopStyle.jersey:
      case PlushTopStyle.superhero:
      case PlushTopStyle.winterCoat:
        return true;
      case PlushTopStyle.tee:
      case PlushTopStyle.festivalDress:
        return false;
    }
  }

  List<Offset> _armPoints() {
    const shoulderL = Offset(90, 140);
    const shoulderR = Offset(150, 140);
    switch (pose) {
      case PlushPose.wave:
        return const [
          shoulderL,
          Offset(70, 172),
          Offset(84, 202),
          shoulderR,
          Offset(180, 128),
          Offset(198, 92),
        ];
      case PlushPose.celebrate:
        return const [
          shoulderL,
          Offset(64, 118),
          Offset(44, 92),
          shoulderR,
          Offset(176, 118),
          Offset(196, 92),
        ];
      case PlushPose.think:
        return const [
          shoulderL,
          Offset(70, 172),
          Offset(84, 202),
          shoulderR,
          Offset(168, 158),
          Offset(146, 106),
        ];
      case PlushPose.listen:
        return const [
          shoulderL,
          Offset(70, 172),
          Offset(84, 202),
          shoulderR,
          Offset(168, 156),
          Offset(166, 112),
        ];
      case PlushPose.sleep:
      case PlushPose.idle:
        return const [
          shoulderL,
          Offset(76, 174),
          Offset(86, 204),
          shoulderR,
          Offset(164, 174),
          Offset(154, 204),
        ];
    }
  }

  // ---------------------------------------------------------------------------
  // Head and face
  // ---------------------------------------------------------------------------

  void _drawHeadGroup(Canvas canvas) {
    final tilt = pose == PlushPose.listen
        ? -0.06
        : pose == PlushPose.sleep
        ? 0.08
        : pose == PlushPose.idle
        ? -0.022
        : 0.0;
    canvas.save();
    if (tilt != 0) {
      canvas.translate(120, 126);
      canvas.rotate(tilt);
      canvas.translate(-120, -126);
    }
    canvas.drawCircle(const Offset(64, 84), 10, _fill(_skin));
    canvas.drawCircle(const Offset(176, 84), 10, _fill(_skin));
    canvas.drawCircle(const Offset(64, 84), 10, _line(_skinEdge, 1.2));
    canvas.drawCircle(const Offset(176, 84), 10, _line(_skinEdge, 1.2));
    final head = _headPath();
    canvas.drawPath(head, _fill(_skin));
    canvas.drawPath(head, _line(_skinEdge, 1.6));
    canvas.save();
    canvas.translate(120, 36);
    canvas.rotate(sway * 0.010);
    canvas.translate(-120, -36);
    _drawHairFront(canvas);
    canvas.restore();
    _drawFace(canvas);
    _drawGlasses(canvas);
    _drawHat(canvas);
    canvas.restore();
  }

  void _drawFace(Canvas canvas) {
    const eyeY = 80.0;
    final closed =
        blink > 0.65 ||
        expression == PlushExpression.sleepy ||
        expression == PlushExpression.joy ||
        pose == PlushPose.sleep;
    final happy =
        expression == PlushExpression.joy || look.eyes == PlushEyeStyle.squint;
    final wide = expression == PlushExpression.surprise;

    _eye(canvas, const Offset(98, eyeY), closed, happy, wide);
    _eye(canvas, const Offset(142, eyeY), closed, happy, wide);

    _brows(canvas);
    _nose(canvas);
    _mouth(canvas);
    _cheeks(canvas);
  }

  void _eye(Canvas canvas, Offset center, bool closed, bool happy, bool wide) {
    final w = wide ? 20.0 : 18.0;
    final h = wide ? 23.0 : 21.0;
    if (happy && !closed) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - w / 2, center.dy + 3)
          ..quadraticBezierTo(
            center.dx,
            center.dy - 10,
            center.dx + w / 2,
            center.dy + 3,
          ),
        _line(_hairEdge, 2.8),
      );
      return;
    }
    if (closed) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - w / 2, center.dy)
          ..quadraticBezierTo(
            center.dx,
            center.dy + 5,
            center.dx + w / 2,
            center.dy,
          ),
        _line(_hairEdge, 2.6),
      );
      return;
    }

    final rect = Rect.fromCenter(center: center, width: w, height: h);
    final gx = gaze.dx.clamp(-3.0, 3.0).toDouble();
    final gy = gaze.dy.clamp(-2.5, 2.5).toDouble();
    final irisCenter = center + Offset(gx, gy + 1);
    final irisR = w * 0.34;

    if (look.eyes == PlushEyeStyle.star) {
      canvas.drawOval(rect, _fill(KidTokens.white));
      canvas.drawPath(_star(irisCenter, 8), _fill(look.eyeColor));
      canvas.drawPath(_star(irisCenter, 8), _line(_hairEdge, 1.0));
    } else {
      // Sclera, then iris, pupil and two catchlights make the eye feel alive.
      canvas.drawOval(rect, _fill(KidTokens.white));
      canvas.drawOval(rect, _line(_hairEdge.withValues(alpha: 0.32), 0.9));
      canvas.drawCircle(irisCenter, irisR, _fill(look.eyeColor));
      canvas.drawCircle(
        irisCenter,
        irisR * 0.52,
        _fill(KidTokens.midnight.withValues(alpha: 0.88)),
      );
      canvas.drawCircle(
        irisCenter + Offset(-irisR * 0.34, -irisR * 0.42),
        irisR * 0.3,
        _fill(KidTokens.white),
      );
      canvas.drawCircle(
        irisCenter + Offset(irisR * 0.34, irisR * 0.28),
        irisR * 0.14,
        _fill(KidTokens.white.withValues(alpha: 0.85)),
      );
      if (look.eyes == PlushEyeStyle.sleepy) {
        // A heavy lid across the top sells the sleepy expression.
        canvas.drawRect(
          Rect.fromLTRB(rect.left - 1, rect.top - 1, rect.right + 1, center.dy),
          _fill(_skin),
        );
        canvas.drawLine(
          Offset(rect.left, center.dy),
          Offset(rect.right, center.dy),
          _line(_hairEdge, 2.2),
        );
      }
    }

    // Upper lash and a soft lower lid.
    canvas.drawArc(
      rect.inflate(0.6),
      math.pi * 1.02,
      math.pi * 0.96,
      false,
      _line(_hairEdge, look.eyes == PlushEyeStyle.cool ? 3.0 : 2.4),
    );
    canvas.drawArc(
      rect.deflate(1.2),
      math.pi * 0.12,
      math.pi * 0.7,
      false,
      _line(_hairEdge.withValues(alpha: 0.35), 1.1),
    );
    if (look.eyes == PlushEyeStyle.cool) {
      canvas.drawLine(
        Offset(rect.left, rect.top + 3),
        Offset(rect.right, rect.top + 3),
        _line(_hairEdge, 2.6),
      );
    }
  }

  void _brows(Canvas canvas) {
    var style = look.brows;
    switch (expression) {
      case PlushExpression.joy:
        style = PlushBrowStyle.arched;
      case PlushExpression.surprise:
        style = PlushBrowStyle.surprised;
      case PlushExpression.sad:
        style = PlushBrowStyle.sad;
      case PlushExpression.sleepy:
        style = PlushBrowStyle.straight;
      case PlushExpression.thinking:
        style = PlushBrowStyle.arched;
      case PlushExpression.smile:
        break;
    }
    final tilt = style == PlushBrowStyle.angry
        ? 0.22
        : style == PlushBrowStyle.sad
        ? -0.20
        : 0.0;
    final y = style == PlushBrowStyle.surprised ? 54.0 : 61.0;
    for (final side in [-1, 1]) {
      final x = 120 + side * 22.0;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(-tilt * side);
      final arch =
          style == PlushBrowStyle.angry ||
              style == PlushBrowStyle.sad ||
              style == PlushBrowStyle.straight
          ? 0.0
          : style == PlushBrowStyle.surprised
          ? -5.0
          : -4.5;
      canvas.drawPath(
        Path()
          ..moveTo(-8.5, 0)
          ..quadraticBezierTo(0, arch, 8.5, 0),
        _line(_hairEdge.withValues(alpha: 0.78), 2.0),
      );
      canvas.restore();
    }
  }

  void _nose(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(118, 92)
        ..quadraticBezierTo(120, 96, 123, 92),
      _line(_skinEdge.withValues(alpha: 0.6), 1.6),
    );
  }

  void _mouth(Canvas canvas) {
    final open = mouthOpen.clamp(0.0, 1.0);
    if (open > 0.05) {
      final w = 12 + 18 * open;
      final h = 6 + 16 * open;
      final rect = Rect.fromCenter(
        center: const Offset(120, 106),
        width: w,
        height: h,
      );
      canvas.drawOval(rect, _fill(const Color(0xFF7A3B3B)));
      canvas.drawOval(rect, _line(_hairEdge, 1.2));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(120, 106 + h * 0.22),
          width: w * 0.55,
          height: h * 0.35,
        ),
        _fill(const Color(0xFFE88A8A)),
      );
      return;
    }

    if (expression == PlushExpression.surprise) {
      final rect = Rect.fromCenter(
        center: const Offset(120, 106),
        width: 12,
        height: 14,
      );
      canvas.drawOval(rect, _fill(const Color(0xFF7A3B3B)));
      canvas.drawOval(rect, _line(_hairEdge, 1.1));
      return;
    }
    if (expression == PlushExpression.sad) {
      canvas.drawPath(
        Path()
          ..moveTo(111, 108)
          ..quadraticBezierTo(120, 102, 129, 108),
        _line(_hairEdge, 2.2),
      );
      return;
    }
    if (expression == PlushExpression.sleepy ||
        expression == PlushExpression.thinking) {
      canvas.drawLine(
        const Offset(112, 106),
        const Offset(128, 106),
        _line(_hairEdge, 2.2),
      );
      return;
    }

    switch (look.mouth) {
      case PlushMouthStyle.bigSmile:
      case PlushMouthStyle.openLaugh:
        final big = look.mouth == PlushMouthStyle.openLaugh;
        final w = big ? 30.0 : 25.0;
        final h = big ? 17.0 : 13.0;
        const top = 102.0;
        final smile = Path()
          ..moveTo(120 - w / 2, top)
          ..quadraticBezierTo(120, top - 2, 120 + w / 2, top)
          ..quadraticBezierTo(120, top + h, 120 - w / 2, top)
          ..close();
        canvas.drawPath(smile, _fill(const Color(0xFF7D3C3C)));
        canvas.drawPath(smile, _line(_hairEdge, 1.2));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(120, top + h * 0.6),
            width: w * 0.45,
            height: h * 0.42,
          ),
          _fill(const Color(0xFFE88A8A)),
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: const Offset(120, 103),
            width: w * 0.82,
            height: h * 0.9,
          ),
          0.2,
          math.pi - 0.4,
          false,
          _line(const Color(0xFFB56A6A).withValues(alpha: 0.55), 1.2),
        );
      case PlushMouthStyle.smallSmile:
        canvas.drawPath(
          Path()
            ..moveTo(110, 104)
            ..quadraticBezierTo(120, 112, 130, 104),
          _line(_hairEdge, 2.2),
        );
        for (final x in [109.0, 131.0]) {
          canvas.drawCircle(
            Offset(x, 103),
            1.3,
            _fill(_hairEdge.withValues(alpha: 0.45)),
          );
        }
      case PlushMouthStyle.surprise:
        final rect = Rect.fromCenter(
          center: const Offset(120, 106),
          width: 11,
          height: 13,
        );
        canvas.drawOval(rect, _fill(const Color(0xFF7A3B3B)));
        canvas.drawOval(rect, _line(_hairEdge, 1.1));
      case PlushMouthStyle.frown:
        canvas.drawPath(
          Path()
            ..moveTo(111, 108)
            ..quadraticBezierTo(120, 100, 129, 108),
          _line(_hairEdge, 2.2),
        );
      case PlushMouthStyle.tongue:
        canvas.drawPath(
          Path()
            ..moveTo(111, 104)
            ..quadraticBezierTo(120, 111, 129, 104),
          _line(_hairEdge, 2.0),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(120, 110), width: 9, height: 7),
          _fill(const Color(0xFFE88A8A)),
        );
    }
  }

  void _cheeks(Canvas canvas) {
    for (final x in [84.0, 156.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 98), width: 24, height: 13),
        _fill(KidTokens.coral.withValues(alpha: 0.13)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 98), width: 15, height: 8),
        _fill(KidTokens.coral.withValues(alpha: 0.26)),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Hair
  // ---------------------------------------------------------------------------

  void _drawHairBack(Canvas canvas) {
    switch (look.hair) {
      case PlushHairStyle.bob:
        _hairPanel(canvas, const Rect.fromLTWH(66, 34, 108, 82), 40);
      case PlushHairStyle.long:
        final longHair = Path()
          ..moveTo(68, 84)
          ..cubicTo(62, 30, 92, 18, 120, 18)
          ..cubicTo(148, 18, 178, 30, 172, 84)
          ..quadraticBezierTo(184, 118, 188, 156)
          ..quadraticBezierTo(120, 166, 52, 156)
          ..quadraticBezierTo(56, 118, 68, 84)
          ..close();
        canvas.drawPath(longHair, _hairFill());
      case PlushHairStyle.curly:
        for (final o in const [
          Offset(90, 50),
          Offset(120, 42),
          Offset(150, 50),
          Offset(78, 74),
          Offset(162, 74),
          Offset(120, 60),
        ]) {
          canvas.drawCircle(o, 30, _hairFill());
        }
      case PlushHairStyle.twinTails:
        _hairPanel(canvas, const Rect.fromLTWH(66, 32, 108, 78), 38);
        for (final x in [50.0, 190.0]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, 92), width: 34, height: 62),
            _hairFill(),
          );
          canvas.drawCircle(Offset(x, 62), 7, _fill(KidTokens.coral));
        }
      case PlushHairStyle.sidePony:
        _hairPanel(canvas, const Rect.fromLTWH(66, 32, 108, 78), 38);
        canvas.save();
        canvas.translate(186, 92);
        canvas.rotate(0.25);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 32, height: 74),
          _hairFill(),
        );
        canvas.restore();
      case PlushHairStyle.braids:
        _hairPanel(canvas, const Rect.fromLTWH(64, 32, 112, 84), 40);
        for (final x in [60.0, 180.0]) {
          for (var i = 0; i < 3; i++) {
            canvas.drawOval(
              Rect.fromCenter(
                center: Offset(x, 104 + i * 15.0),
                width: 22,
                height: 18,
              ),
              _fill(i.isEven ? _hair : PlushPalette.shade(_hair)),
            );
          }
          canvas.drawCircle(Offset(x, 152), 5, _fill(KidTokens.marigold));
        }
      case PlushHairStyle.afro:
        canvas.drawCircle(const Offset(120, 60), 62, _hairFill());
      case PlushHairStyle.spiky:
        _hairPanel(canvas, const Rect.fromLTWH(68, 30, 104, 70), 36);
      case PlushHairStyle.pixie:
        _hairPanel(canvas, const Rect.fromLTWH(72, 30, 96, 54), 30);
      case PlushHairStyle.messy:
        _hairPanel(canvas, const Rect.fromLTWH(68, 30, 104, 64), 32);
      case PlushHairStyle.sidePart:
      case PlushHairStyle.slick:
      case PlushHairStyle.fauxHawk:
      case PlushHairStyle.bowl:
        _hairPanel(canvas, const Rect.fromLTWH(70, 30, 100, 58), 32);
    }
  }

  void _hairPanel(Canvas canvas, Rect rect, double radius) {
    final r = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(r, _hairFill());
    canvas.drawRRect(r, _line(_hairEdge, 1.2));
  }

  void _drawHairFront(Canvas canvas) {
    final cap = Path()
      ..moveTo(62, 72)
      ..cubicTo(60, 30, 86, 12, 120, 12)
      ..cubicTo(154, 12, 180, 30, 178, 72)
      ..quadraticBezierTo(150, 52, 120, 58)
      ..quadraticBezierTo(90, 52, 62, 72)
      ..close();

    switch (look.hair) {
      case PlushHairStyle.bob:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        _fringe(canvas, 64, 172, 62, _hair);
      case PlushHairStyle.long:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        canvas.drawPath(
          Path()
            ..moveTo(70, 64)
            ..quadraticBezierTo(96, 48, 118, 62)
            ..lineTo(118, 44)
            ..quadraticBezierTo(94, 34, 74, 52)
            ..close(),
          _fill(PlushPalette.shade(_hair)),
        );
        canvas.drawPath(
          Path()
            ..moveTo(170, 64)
            ..quadraticBezierTo(144, 48, 122, 62)
            ..lineTo(122, 44)
            ..quadraticBezierTo(146, 34, 166, 52)
            ..close(),
          _fill(PlushPalette.shade(_hair)),
        );
        canvas.drawLine(
          const Offset(120, 20),
          const Offset(120, 58),
          _line(_hairEdge.withValues(alpha: 0.55), 1.4),
        );
      case PlushHairStyle.curly:
        canvas.drawPath(cap, _hairFill());
        for (final x in [86.0, 104.0, 122.0, 140.0, 158.0]) {
          canvas.drawCircle(Offset(x, 50), 14, _hairFill());
        }
      case PlushHairStyle.twinTails:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        _fringe(canvas, 70, 166, 60, _hair);
      case PlushHairStyle.sidePony:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        canvas.drawPath(
          Path()
            ..moveTo(72, 60)
            ..quadraticBezierTo(104, 34, 168, 52)
            ..quadraticBezierTo(140, 66, 110, 64)
            ..close(),
          _fill(PlushPalette.shade(_hair)),
        );
      case PlushHairStyle.braids:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        canvas.drawLine(
          const Offset(120, 22),
          const Offset(120, 60),
          _line(PlushPalette.shade(_hair), 2),
        );
      case PlushHairStyle.afro:
        for (final o in const [
          Offset(82, 52),
          Offset(102, 38),
          Offset(126, 34),
          Offset(150, 44),
          Offset(162, 62),
        ]) {
          canvas.drawCircle(o, 18, _hairFill());
        }
      case PlushHairStyle.spiky:
        canvas.drawPath(cap, _hairFill());
        for (var i = 0; i < 5; i++) {
          final x = 82.0 + i * 19;
          canvas.drawPath(
            Path()
              ..moveTo(x, 34)
              ..lineTo(x + 9, 6)
              ..lineTo(x + 18, 34)
              ..close(),
            _hairFill(),
          );
        }
      case PlushHairStyle.pixie:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        canvas.drawPath(
          Path()
            ..moveTo(72, 58)
            ..quadraticBezierTo(112, 30, 170, 54)
            ..quadraticBezierTo(138, 58, 108, 66)
            ..close(),
          _fill(PlushPalette.shade(_hair)),
        );
      case PlushHairStyle.messy:
        canvas.drawPath(cap, _hairFill());
        for (final t in const [
          [84.0, 28.0, 74.0, 4.0, 100.0, 18.0],
          [118.0, 22.0, 126.0, 0.0, 138.0, 22.0],
          [148.0, 30.0, 168.0, 6.0, 162.0, 34.0],
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(t[0], t[1])
              ..lineTo(t[2], t[3])
              ..lineTo(t[4], t[5])
              ..close(),
            _hairFill(),
          );
        }
      case PlushHairStyle.sidePart:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        canvas.drawLine(
          const Offset(108, 22),
          const Offset(102, 58),
          _line(PlushPalette.shade(_hair), 2),
        );
        canvas.drawPath(
          Path()
            ..moveTo(104, 40)
            ..quadraticBezierTo(140, 28, 170, 56)
            ..quadraticBezierTo(140, 54, 112, 60)
            ..close(),
          _fill(PlushPalette.shade(_hair)),
        );
      case PlushHairStyle.slick:
        canvas.drawPath(cap, _hairFill());
        canvas.drawPath(cap, _line(_hairEdge, 1.2));
        for (final y in [40.0, 50.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(80, y)
              ..quadraticBezierTo(120, y - 10, 160, y),
            _line(PlushPalette.tint(_hair), 1.6),
          );
        }
      case PlushHairStyle.fauxHawk:
        canvas.drawPath(cap, _fill(PlushPalette.shade(_hair)));
        canvas.drawPath(
          Path()
            ..moveTo(104, 46)
            ..quadraticBezierTo(112, 6, 124, 10)
            ..quadraticBezierTo(134, 14, 138, 48)
            ..close(),
          _hairFill(),
        );
      case PlushHairStyle.bowl:
        canvas.drawPath(
          Path()
            ..moveTo(62, 74)
            ..cubicTo(60, 26, 92, 12, 120, 12)
            ..cubicTo(148, 12, 180, 26, 178, 74)
            ..quadraticBezierTo(120, 92, 62, 74)
            ..close(),
          _hairFill(),
        );
        canvas.drawPath(
          Path()
            ..moveTo(66, 62)
            ..quadraticBezierTo(120, 78, 174, 62),
          _line(_hairEdge, 1.4),
        );
    }

    // A soft sheen and two strands keep the hair from reading as a flat mask.
    final shine = Color.lerp(_hair, KidTokens.white, 0.24)!;
    canvas.drawPath(
      Path()
        ..moveTo(80, 46)
        ..quadraticBezierTo(120, 26, 160, 46)
        ..quadraticBezierTo(122, 38, 80, 46)
        ..close(),
      _fill(shine.withValues(alpha: 0.42)),
    );
    for (final x in [88.0, 152.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 40)
          ..quadraticBezierTo(x + (x < 120 ? 5 : -5), 50, x, 58),
        _line(shine.withValues(alpha: 0.32), 1.3),
      );
    }
  }

  void _fringe(
    Canvas canvas,
    double left,
    double right,
    double y,
    Color color,
  ) {
    final path = Path()
      ..moveTo(left, y)
      ..quadraticBezierTo(120, y - 18, right, y)
      ..quadraticBezierTo(120, y + 8, left, y)
      ..close();
    canvas.drawPath(path, _fill(PlushPalette.shade(color)));
  }

  // ---------------------------------------------------------------------------
  // Outfits
  // ---------------------------------------------------------------------------

  void _drawTopDetails(Canvas canvas) {
    switch (look.top) {
      case PlushTopStyle.tee:
        _hemStitch(canvas, 208);
      case PlushTopStyle.hoodie:
        _hemStitch(canvas, 208);
        canvas.drawPath(
          Path()
            ..moveTo(94, 150)
            ..quadraticBezierTo(120, 138, 146, 150),
          _line(_fabricEdge.withValues(alpha: 0.55), 2),
        );
        final pocket = RRect.fromRectAndRadius(
          const Rect.fromLTWH(98, 176, 44, 24),
          const Radius.circular(9),
        );
        canvas.drawRRect(pocket, _line(_fabricEdge, 1.4));
        for (final x in [112.0, 128.0]) {
          canvas.drawLine(
            Offset(x, 140),
            Offset(x, 160),
            _line(KidTokens.white.withValues(alpha: 0.85), 2),
          );
        }
      case PlushTopStyle.denimJacket:
        _hemStitch(canvas, 208);
        canvas.drawLine(
          const Offset(120, 128),
          const Offset(120, 206),
          _line(PlushPalette.shade(_fabric), 2),
        );
        for (final y in [150.0, 172.0, 194.0]) {
          canvas.drawCircle(Offset(120, y), 2.2, _fill(_fabricEdge));
        }
        for (final x in [96.0, 144.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 10, 168, 20, 16),
              const Radius.circular(4),
            ),
            _line(_fabricEdge, 1.2),
          );
        }
      case PlushTopStyle.school:
        _hemStitch(canvas, 208);
        canvas.drawPath(
          Path()
            ..moveTo(104, 126)
            ..lineTo(120, 146)
            ..lineTo(136, 126)
            ..close(),
          _fill(KidTokens.white),
        );
        canvas.drawPath(
          Path()
            ..moveTo(118, 140)
            ..lineTo(122, 140)
            ..lineTo(126, 178)
            ..lineTo(120, 186)
            ..lineTo(114, 178)
            ..close(),
          _fill(KidTokens.coral),
        );
        canvas.drawCircle(const Offset(144, 158), 4, _fill(KidTokens.marigold));
      case PlushTopStyle.jersey:
        _hemStitch(canvas, 208);
        for (final y in [156.0, 170.0]) {
          canvas.drawLine(
            Offset(86, y),
            Offset(154, y),
            _line(KidTokens.white.withValues(alpha: 0.7), 3),
          );
        }
        canvas.drawCircle(const Offset(120, 146), 9, _fill(KidTokens.white));
        canvas.drawCircle(const Offset(120, 146), 9, _line(_fabricEdge, 1.2));
        canvas.drawLine(
          const Offset(120, 140),
          const Offset(120, 152),
          _line(_fabricEdge, 2),
        );
      case PlushTopStyle.superhero:
        _hemStitch(canvas, 208);
        canvas.drawPath(
          _star(const Offset(120, 150), 12),
          _fill(KidTokens.marigold),
        );
        canvas.drawLine(
          const Offset(82, 192),
          const Offset(158, 192),
          _line(KidTokens.midnight.withValues(alpha: 0.6), 5),
        );
      case PlushTopStyle.winterCoat:
        _hemStitch(canvas, 216);
        canvas.drawPath(
          Path()
            ..moveTo(96, 124)
            ..quadraticBezierTo(120, 142, 144, 124)
            ..lineTo(144, 132)
            ..quadraticBezierTo(120, 150, 96, 132)
            ..close(),
          _fill(KidTokens.white.withValues(alpha: 0.85)),
        );
        for (final y in [154.0, 176.0, 198.0]) {
          canvas.drawCircle(
            Offset(120, y),
            2.6,
            _fill(PlushPalette.edge(_fabric)),
          );
        }
      case PlushTopStyle.festivalDress:
        _drawDressSkirt(canvas);
    }
  }

  void _hemStitch(Canvas canvas, double y) {
    canvas.drawPath(
      Path()
        ..moveTo(84, y)
        ..quadraticBezierTo(120, y + 8, 156, y),
      _line(_fabricEdge.withValues(alpha: 0.5), 1.3),
    );
  }

  void _drawDressSkirt(Canvas canvas) {
    final path = Path()
      ..moveTo(88, 176)
      ..lineTo(152, 176)
      ..lineTo(172, 232)
      ..quadraticBezierTo(120, 242, 68, 232)
      ..close();
    canvas.drawPath(path, _fabricFill());
    canvas.drawPath(path, _line(_fabricEdge, 1.6));
    canvas.drawPath(
      Path()
        ..moveTo(74, 226)
        ..quadraticBezierTo(120, 236, 166, 226),
      _line(KidTokens.marigold, 3),
    );
    for (final x in [100.0, 120.0, 140.0]) {
      canvas.drawLine(
        Offset(x, 180),
        Offset(x + (x - 120) * 0.3, 226),
        _line(_fabricEdge.withValues(alpha: 0.35), 1.2),
      );
    }
  }

  void _drawBottom(Canvas canvas) {
    if (look.top == PlushTopStyle.festivalDress) return;
    final color = look.bottom.fabric;
    final edge = PlushPalette.edge(color);
    if (look.bottom == PlushBottomStyle.skirt) {
      final path = Path()
        ..moveTo(88, 196)
        ..lineTo(152, 196)
        ..lineTo(168, 228)
        ..quadraticBezierTo(120, 238, 72, 228)
        ..close();
      canvas.drawPath(path, _fill(color));
      canvas.drawPath(path, _line(edge, 1.5));
      for (final x in [100.0, 120.0, 140.0]) {
        canvas.drawLine(
          Offset(x, 200),
          Offset(x + (x - 120) * 0.5, 228),
          _line(edge.withValues(alpha: 0.4), 1.2),
        );
      }
      return;
    }
    if (look.bottom == PlushBottomStyle.kurta) {
      final path = Path()
        ..moveTo(88, 190)
        ..lineTo(152, 190)
        ..lineTo(158, 236)
        ..lineTo(82, 236)
        ..close();
      canvas.drawPath(path, _fill(color));
      canvas.drawPath(path, _line(edge, 1.5));
      canvas.drawLine(
        const Offset(120, 196),
        const Offset(120, 236),
        _line(edge.withValues(alpha: 0.5), 1.4),
      );
      return;
    }
    final bottom = look.bottom == PlushBottomStyle.shorts ? 222.0 : 236.0;
    final path = Path()
      ..moveTo(88, 196)
      ..lineTo(152, 196)
      ..lineTo(156, bottom)
      ..lineTo(128, bottom)
      ..lineTo(120, 212)
      ..lineTo(112, bottom)
      ..lineTo(84, bottom)
      ..close();
    canvas.drawPath(path, _fill(color));
    canvas.drawPath(path, _line(edge, 1.5));
    canvas.drawLine(
      const Offset(86, 202),
      const Offset(154, 202),
      _line(edge.withValues(alpha: 0.45), 1.3),
    );
    _dashLine(
      canvas,
      Offset(87, bottom - 4),
      Offset(111, bottom - 4),
      edge.withValues(alpha: 0.4),
      dash: 4,
      gap: 4,
    );
    _dashLine(
      canvas,
      Offset(129, bottom - 4),
      Offset(153, bottom - 4),
      edge.withValues(alpha: 0.4),
      dash: 4,
      gap: 4,
    );
    if (look.bottom == PlushBottomStyle.cargo) {
      for (final x in [94.0, 146.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 8, 218, 16, 14),
            const Radius.circular(4),
          ),
          _line(edge, 1.2),
        );
      }
    }
    if (look.bottom == PlushBottomStyle.joggers) {
      for (final x in [92.0, 148.0]) {
        canvas.drawLine(Offset(x, 230), Offset(x + 8, 230), _line(edge, 3));
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Accessories
  // ---------------------------------------------------------------------------

  void _drawGlasses(Canvas canvas) {
    final style = look.glasses;
    if (style == null) return;
    final color = style == PlushGlassesStyle.heart
        ? KidTokens.coral
        : style == PlushGlassesStyle.star
        ? KidTokens.marigold
        : KidTokens.midnight;
    for (final x in [98.0, 142.0]) {
      if (style == PlushGlassesStyle.round) {
        canvas.drawCircle(
          Offset(x, 80),
          12,
          _fill(color.withValues(alpha: 0.2)),
        );
        canvas.drawCircle(Offset(x, 80), 12, _line(color, 2));
      } else if (style == PlushGlassesStyle.heart) {
        canvas.drawPath(_heart(Offset(x, 80), 13), _line(color, 2));
      } else if (style == PlushGlassesStyle.star) {
        canvas.drawPath(_star(Offset(x, 80), 12), _line(color, 2));
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, 80), width: 28, height: 16),
            const Radius.circular(5),
          ),
          _fill(color.withValues(alpha: 0.75)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, 80), width: 28, height: 16),
            const Radius.circular(5),
          ),
          _line(color, 1.4),
        );
      }
    }
    canvas.drawLine(
      const Offset(112, 80),
      const Offset(128, 80),
      _line(color, 2),
    );
    canvas.drawLine(
      const Offset(72, 78),
      const Offset(62, 72),
      _line(color, 2),
    );
    canvas.drawLine(
      const Offset(168, 78),
      const Offset(178, 72),
      _line(color, 2),
    );
  }

  void _drawHat(Canvas canvas) {
    final style = look.hat;
    if (style == null) return;
    final color = style.fabric;
    final edge = PlushPalette.edge(color);
    switch (style) {
      case PlushHatStyle.cap:
        canvas.drawPath(
          Path()
            ..moveTo(70, 44)
            ..cubicTo(70, 14, 94, 4, 120, 4)
            ..cubicTo(146, 4, 170, 14, 170, 44)
            ..close(),
          _fill(color),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(120, 34, 52, 11),
            const Radius.circular(5),
          ),
          _fill(PlushPalette.shade(color)),
        );
        canvas.drawCircle(const Offset(120, 8), 3, _fill(KidTokens.white));
      case PlushHatStyle.beanie:
        canvas.drawPath(
          Path()
            ..moveTo(72, 42)
            ..cubicTo(72, 8, 96, 0, 120, 0)
            ..cubicTo(144, 0, 168, 8, 168, 42)
            ..close(),
          _fill(color),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(70, 34, 100, 16),
            const Radius.circular(8),
          ),
          _fill(PlushPalette.shade(color)),
        );
        for (var i = 0; i < 6; i++) {
          canvas.drawLine(
            Offset(78 + i * 17, 36),
            Offset(78 + i * 17, 48),
            _line(edge.withValues(alpha: 0.5), 1.2),
          );
        }
      case PlushHatStyle.crown:
        final path = Path()
          ..moveTo(84, 42)
          ..lineTo(88, 8)
          ..lineTo(104, 26)
          ..lineTo(120, 2)
          ..lineTo(136, 26)
          ..lineTo(152, 8)
          ..lineTo(156, 42)
          ..close();
        canvas.drawPath(path, _fill(color));
        canvas.drawPath(path, _line(edge, 1.4));
        for (final x in [88.0, 120.0, 152.0]) {
          canvas.drawCircle(Offset(x, 10), 3, _fill(KidTokens.coral));
        }
      case PlushHatStyle.flowerCrown:
        for (var i = 0; i < 5; i++) {
          final x = 86.0 + i * 17;
          final y = 34.0 - math.sin(i / 4 * math.pi) * 16;
          for (var p = 0; p < 5; p++) {
            final a = p / 5 * math.pi * 2;
            canvas.drawCircle(
              Offset(x + math.cos(a) * 4.5, y + math.sin(a) * 4.5),
              3.6,
              _fill(KidTokens.white),
            );
          }
          canvas.drawCircle(Offset(x, y), 3.4, _fill(color));
        }
      case PlushHatStyle.birthday:
        canvas.drawPath(
          Path()
            ..moveTo(120, -6)
            ..lineTo(98, 38)
            ..lineTo(142, 38)
            ..close(),
          _fill(color),
        );
        canvas.drawCircle(const Offset(120, -6), 7, _fill(KidTokens.marigold));
        for (final o in const [
          Offset(110, 22),
          Offset(130, 24),
          Offset(120, 32),
        ]) {
          canvas.drawCircle(o, 2.5, _fill(KidTokens.white));
        }
      case PlushHatStyle.headphones:
        canvas.drawArc(
          const Rect.fromLTWH(66, 6, 108, 90),
          math.pi,
          math.pi,
          false,
          _line(color, 8),
        );
        for (final x in [68.0, 172.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, 80), width: 16, height: 26),
              const Radius.circular(7),
            ),
            _fill(color),
          );
        }
    }
  }

  void _drawAccessory(Canvas canvas) {
    final style = look.accessory;
    if (style == null) return;
    final metal = style.metal;
    switch (style) {
      case PlushAccessoryStyle.goldChain:
        _necklaceArc(canvas, metal, 6, filled: false);
      case PlushAccessoryStyle.pearl:
        _necklaceArc(canvas, metal, 6, filled: true);
      case PlushAccessoryStyle.shell:
        _necklaceArc(canvas, metal, 3, filled: true);
        canvas.drawPath(
          Path()
            ..moveTo(120, 142)
            ..quadraticBezierTo(110, 150, 120, 154)
            ..quadraticBezierTo(130, 150, 120, 142),
          _fill(KidTokens.marigold),
        );
      case PlushAccessoryStyle.medal:
        _necklaceArc(canvas, KidTokens.coral, 2, filled: false);
        canvas.drawCircle(const Offset(120, 148), 9, _fill(metal));
        canvas.drawCircle(
          const Offset(120, 148),
          9,
          _line(PlushPalette.edge(metal), 1.4),
        );
      case PlushAccessoryStyle.smartWatch:
        final wrist = _armPoints()[5];
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: wrist, width: 18, height: 14),
            const Radius.circular(4),
          ),
          _fill(metal),
        );
        canvas.drawCircle(wrist, 2.4, _fill(KidTokens.sky100));
      case PlushAccessoryStyle.band:
        final wrist = _armPoints()[2];
        canvas.drawLine(
          Offset(wrist.dx - 9, wrist.dy - 2),
          Offset(wrist.dx + 9, wrist.dy - 2),
          _line(metal, 4),
        );
      case PlushAccessoryStyle.wand:
        _handProp(canvas, (c) {
          c.drawLine(
            const Offset(0, 18),
            const Offset(0, -10),
            _line(PlushPalette.cocoa, 4),
          );
          c.drawPath(_star(const Offset(0, -18), 9), _fill(metal));
        });
      case PlushAccessoryStyle.sword:
        _handProp(canvas, (c) {
          c.drawLine(
            const Offset(0, 22),
            const Offset(0, -6),
            _line(KidTokens.white, 6),
          );
          c.drawLine(const Offset(-9, 2), const Offset(9, 2), _line(metal, 4));
          c.drawLine(
            const Offset(0, -6),
            const Offset(0, -22),
            _line(PlushPalette.edge(metal), 4),
          );
        });
      case PlushAccessoryStyle.flag:
        _handProp(canvas, (c) {
          c.drawLine(
            const Offset(0, 24),
            const Offset(0, -22),
            _line(PlushPalette.cocoa, 3),
          );
          c.drawPath(
            Path()
              ..moveTo(0, -22)
              ..lineTo(24, -14)
              ..lineTo(0, -4)
              ..close(),
            _fill(metal),
          );
        });
    }
  }

  void _necklaceArc(
    Canvas canvas,
    Color color,
    double radius, {
    required bool filled,
  }) {
    final path = Path()
      ..moveTo(101, 126)
      ..quadraticBezierTo(120, 142, 139, 126);
    if (filled) {
      for (final t in [0.2, 0.4, 0.6, 0.8]) {
        final metric = path.computeMetrics().first;
        final pos = metric.getTangentForOffset(metric.length * t)?.position;
        if (pos != null) canvas.drawCircle(pos, radius, _fill(color));
      }
    } else {
      canvas.drawPath(path, _line(color, radius));
    }
  }

  void _handProp(Canvas canvas, void Function(Canvas) draw) {
    final wrist = _armPoints()[5];
    canvas.save();
    canvas.translate(wrist.dx, wrist.dy - 6);
    draw(canvas);
    canvas.restore();
  }

  void _drawBack(Canvas canvas) {
    final style = look.back;
    if (style == null) return;
    switch (style) {
      case PlushBackStyle.wings:
        for (final side in [-1, 1]) {
          canvas.save();
          canvas.translate(120 + side * 58, 166);
          canvas.rotate(side * 0.55);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 30, height: 82),
            _fill(KidTokens.white.withValues(alpha: 0.92)),
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 30, height: 82),
            _line(KidTokens.sky.withValues(alpha: 0.6), 1.4),
          );
          canvas.restore();
        }
      case PlushBackStyle.jetpack:
        for (final x in [70.0, 170.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset(x, 166), width: 24, height: 60),
              const Radius.circular(11),
            ),
            _fill(const Color(0xFF8A94A6)),
          );
        }
        for (final x in [70.0, 170.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(x - 7, 194)
              ..lineTo(x, 216)
              ..lineTo(x + 7, 194)
              ..close(),
            _fill(KidTokens.marigold),
          );
        }
      case PlushBackStyle.backpack:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(72, 132, 96, 92),
            const Radius.circular(22),
          ),
          _fill(const Color(0xFF7B61FF)),
        );
        canvas.drawLine(
          const Offset(86, 138),
          const Offset(86, 194),
          _line(KidTokens.white.withValues(alpha: 0.5), 2),
        );
        canvas.drawLine(
          const Offset(154, 138),
          const Offset(154, 194),
          _line(KidTokens.white.withValues(alpha: 0.5), 2),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(104, 176, 32, 26),
            const Radius.circular(8),
          ),
          _fill(const Color(0xFF5A45C9)),
        );
      case PlushBackStyle.bow:
        canvas.drawArc(
          const Rect.fromLTWH(62, 116, 116, 120),
          -math.pi / 2,
          math.pi,
          false,
          _line(PlushPalette.cocoa, 4),
        );
        canvas.drawLine(
          const Offset(62, 136),
          const Offset(62, 214),
          _line(KidTokens.white.withValues(alpha: 0.85), 1.4),
        );
      case PlushBackStyle.cape:
        final path = Path()
          ..moveTo(86, 136)
          ..lineTo(60, 228)
          ..quadraticBezierTo(120, 244, 180, 228)
          ..lineTo(154, 136)
          ..close();
        canvas.drawPath(path, _fill(KidTokens.coral.withValues(alpha: 0.9)));
        canvas.drawPath(path, _line(KidTokens.coral700, 1.4));
    }
  }

  // ---------------------------------------------------------------------------
  // Pets and effects
  // ---------------------------------------------------------------------------

  void _drawPet(Canvas canvas) {
    final style = look.pet;
    if (style == null) return;
    final body = style.body;
    final accent = style.accent;
    const center = Offset(192, 236);
    canvas.drawCircle(center, 20, _fill(body));
    canvas.drawCircle(center, 20, _line(PlushPalette.edge(body), 1.4));

    switch (style) {
      case PlushPetStyle.panda:
        for (final side in [-1, 1]) {
          canvas.drawCircle(center + Offset(side * 14, -16), 7, _fill(accent));
        }
        for (final side in [-1, 1]) {
          canvas.save();
          canvas.translate(center.dx + side * 7, center.dy - 2);
          canvas.rotate(side * 0.35);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 11, height: 8),
            _fill(accent),
          );
          canvas.restore();
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: center + const Offset(0, 9),
            width: 15,
            height: 10,
          ),
          _fill(KidTokens.white),
        );
        canvas.drawCircle(center + const Offset(0, 7), 2.6, _fill(accent));
      case PlushPetStyle.puppy:
        for (final side in [-1, 1]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: center + Offset(side * 18, -6),
              width: 12,
              height: 26,
            ),
            _fill(accent),
          );
        }
        canvas.drawCircle(center + const Offset(0, 6), 8, _fill(accent));
        canvas.drawCircle(
          center + const Offset(0, 4),
          3,
          _fill(KidTokens.midnight),
        );
      case PlushPetStyle.kitten:
        for (final side in [-1, 1]) {
          final ear = Path()
            ..moveTo(center.dx + side * 16 - 8, center.dy - 12)
            ..lineTo(center.dx + side * 16, center.dy - 32)
            ..lineTo(center.dx + side * 16 + 8, center.dy - 12)
            ..close();
          canvas.drawPath(ear, _fill(body));
          canvas.drawPath(
            Path()
              ..moveTo(center.dx + side * 16 - 4, center.dy - 14)
              ..lineTo(center.dx + side * 16, center.dy - 25)
              ..lineTo(center.dx + side * 16 + 4, center.dy - 14)
              ..close(),
            _fill(accent),
          );
        }
        canvas.drawCircle(center + const Offset(0, 6), 7, _fill(accent));
        for (final side in [-1, 1]) {
          canvas.drawLine(
            center + Offset(side * 6, 6),
            center + Offset(side * 20, 10),
            _line(KidTokens.midnight.withValues(alpha: 0.4), 1),
          );
        }
      case PlushPetStyle.dragon:
        for (final side in [-1, 1]) {
          canvas.drawPath(
            Path()
              ..moveTo(center.dx + side * 12, center.dy - 4)
              ..lineTo(center.dx + side * 34, center.dy - 22)
              ..lineTo(center.dx + side * 28, center.dy + 6)
              ..close(),
            _fill(accent),
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(center.dx + 16, center.dy + 10)
            ..quadraticBezierTo(
              center.dx + 34,
              center.dy + 22,
              center.dx + 24,
              center.dy + 30,
            ),
          _line(accent, 4),
        );
      case PlushPetStyle.bunny:
        for (final side in [-1, 1]) {
          canvas.drawOval(
            Rect.fromCenter(
              center: center + Offset(side * 9, -28),
              width: 12,
              height: 32,
            ),
            _fill(body),
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: center + Offset(side * 9, -28),
              width: 12,
              height: 32,
            ),
            _line(PlushPalette.edge(body), 1.1),
          );
        }
        canvas.drawCircle(center + const Offset(0, 6), 6, _fill(accent));
      case PlushPetStyle.turtle:
        canvas.drawOval(
          Rect.fromCenter(
            center: center + const Offset(0, 2),
            width: 38,
            height: 28,
          ),
          _fill(accent),
        );
        for (final o in const [Offset(-10, 0), Offset(10, 0), Offset(0, -8)]) {
          canvas.drawCircle(center + o, 4, _fill(PlushPalette.shade(accent)));
        }
        canvas.drawCircle(center + const Offset(20, 6), 6, _fill(body));
      case PlushPetStyle.fox:
        for (final side in [-1, 1]) {
          final ear = Path()
            ..moveTo(center.dx + side * 12, center.dy - 12)
            ..lineTo(center.dx + side * 16, center.dy - 32)
            ..lineTo(center.dx + side * 22, center.dy - 10)
            ..close();
          canvas.drawPath(ear, _fill(body));
          canvas.drawPath(
            Path()
              ..moveTo(center.dx + side * 15, center.dy - 14)
              ..lineTo(center.dx + side * 16, center.dy - 25)
              ..lineTo(center.dx + side * 19, center.dy - 13)
              ..close(),
            _fill(accent),
          );
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: center + const Offset(0, 8),
            width: 16,
            height: 10,
          ),
          _fill(accent),
        );
        canvas.drawPath(
          Path()
            ..moveTo(center.dx + 18, center.dy + 6)
            ..quadraticBezierTo(
              center.dx + 34,
              center.dy,
              center.dx + 30,
              center.dy + 18,
            )
            ..close(),
          _fill(accent),
        );
    }

    for (final side in [-1, 1]) {
      canvas.drawCircle(
        center + Offset(side * 7, -2),
        1.8,
        _fill(KidTokens.midnight),
      );
    }
  }

  void _drawEffect(Canvas canvas) {
    final style = look.effect;
    if (style == null) return;
    final color = style.color;
    switch (style) {
      case PlushEffectStyle.sparkle:
        for (final o in const [
          Offset(52, 88),
          Offset(188, 72),
          Offset(62, 196),
          Offset(198, 188),
        ]) {
          canvas.drawPath(_star(o, 7), _fill(color.withValues(alpha: 0.85)));
        }
        canvas.drawCircle(
          const Offset(120, 150),
          96,
          _line(color.withValues(alpha: 0.35), 1.2),
        );
      case PlushEffectStyle.fire:
        for (final x in [54.0, 80.0, 160.0, 186.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(x - 10, 254)
              ..quadraticBezierTo(x - 4, 214, x, 198)
              ..quadraticBezierTo(x + 8, 224, x + 10, 254)
              ..close(),
            _fill(color.withValues(alpha: 0.55)),
          );
        }
      case PlushEffectStyle.rainbow:
        for (var i = 0; i < 3; i++) {
          canvas.drawArc(
            Rect.fromCircle(
              center: const Offset(120, 150),
              radius: 96.0 + i * 8,
            ),
            math.pi,
            math.pi,
            false,
            _line(
              [
                KidTokens.coral,
                KidTokens.marigold,
                KidTokens.sky,
              ][i].withValues(alpha: 0.55),
              4,
            ),
          );
        }
      case PlushEffectStyle.halo:
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(120, 10), width: 70, height: 16),
          _line(color.withValues(alpha: 0.9), 4),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(120, 10), width: 70, height: 16),
          _fill(color.withValues(alpha: 0.15)),
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static void _capsule(
    Canvas canvas,
    Offset a,
    Offset b,
    double width,
    Color color, {
    Color? edge,
    String? cacheKey,
  }) {
    final d = b - a;
    final len = d.distance;
    if (len < 0.01) return;
    final angle = math.atan2(d.dy, d.dx);
    canvas.save();
    canvas.translate(a.dx, a.dy);
    canvas.rotate(angle);
    final rect = Rect.fromLTWH(0, -width / 2, len, width);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(width / 2));
    canvas.drawRRect(rr, Paint()..color = color);
    if (edge != null) {
      canvas.drawRRect(
        rr,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    canvas.restore();
  }

  static void _dashLine(
    Canvas canvas,
    Offset a,
    Offset b,
    Color color, {
    double dash = 4,
    double gap = 4,
    double width = 1.2,
  }) {
    final total = (b - a).distance;
    if (total < 0.1) return;
    final dir = (b - a) / total;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (double d = 0; d < total; d += dash + gap) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
    }
  }

  static Path _star(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = Offset(
        center.dx + math.cos(a) * r,
        center.dy + math.sin(a) * r,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  static Path _heart(Offset center, double radius) {
    final path = Path();
    final r = radius;
    path.moveTo(center.dx, center.dy + r * 0.8);
    path.cubicTo(
      center.dx - r * 1.6,
      center.dy - r * 0.2,
      center.dx - r * 0.7,
      center.dy - r * 1.1,
      center.dx,
      center.dy - r * 0.25,
    );
    path.cubicTo(
      center.dx + r * 0.7,
      center.dy - r * 1.1,
      center.dx + r * 1.6,
      center.dy - r * 0.2,
      center.dx,
      center.dy + r * 0.8,
    );
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant PlushPainter old) {
    return old.look != look ||
        old.expression != expression ||
        old.pose != pose ||
        old.gaze != gaze ||
        old.mouthOpen != mouthOpen ||
        old.blink != blink ||
        old.breath != breath ||
        old.sway != sway ||
        old.focus != focus;
  }
}
