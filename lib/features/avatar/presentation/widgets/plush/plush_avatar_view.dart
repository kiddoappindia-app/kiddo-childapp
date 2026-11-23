import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

/// Renders the plush character and owns the small idle motion.
///
/// The painter is a pure function of `look + behaviour state`; the ticker only
/// feeds `breath` and `blink`, so a future companion controller can drive the
/// same parameters directly.
class PlushAvatarView extends StatefulWidget {
  const PlushAvatarView({
    super.key,
    required this.look,
    this.expression = PlushExpression.smile,
    this.pose = PlushPose.idle,
    this.gaze = Offset.zero,
    this.mouthOpen = 0,
    this.blink = 0,
    this.breath = 0,
    this.focus = PlushFocus.full,
    this.animate = true,
    this.size = 200,
    this.sway = 0,
  });

  final PlushLook look;
  final PlushExpression expression;
  final PlushPose pose;
  final Offset gaze;
  final double mouthOpen;
  final double blink;
  final double breath;
  final PlushFocus focus;
  final bool animate;
  final double size;
  final double sway;

  @override
  State<PlushAvatarView> createState() => _PlushAvatarViewState();
}

class _PlushAvatarViewState extends State<PlushAvatarView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _breath;
  Timer? _blinkTimer;
  Timer? _blinkReset;
  final math.Random _random = math.Random();
  double _blink = 0;
  bool _animationsOn = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.animate) {
      _breath.repeat(reverse: true);
      _scheduleBlink();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final enabled = widget.animate && !reduceMotion;
    if (enabled == _animationsOn) return;
    _animationsOn = enabled;
    if (enabled) {
      _breath.repeat(reverse: true);
      _scheduleBlink();
    } else {
      _breath.stop();
      _blinkTimer?.cancel();
      _blinkReset?.cancel();
      _blink = 0;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_animationsOn) return;
    if (state == AppLifecycleState.resumed) {
      _breath.repeat(reverse: true);
      _scheduleBlink();
    } else {
      _breath.stop();
      _blinkTimer?.cancel();
      _blinkReset?.cancel();
      _blink = 0;
    }
  }

  void _scheduleBlink() {
    if (!mounted || !_animationsOn) return;
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 4000 + _random.nextInt(2000)),
      () {
        if (!mounted) return;
        setState(() => _blink = 1);
        _blinkReset?.cancel();
        _blinkReset = Timer(const Duration(milliseconds: 120), () {
          if (!mounted) return;
          setState(() => _blink = 0);
          _scheduleBlink();
        });
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _blinkTimer?.cancel();
    _blinkReset?.cancel();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _breath,
          builder: (context, _) {
            final breath = _animationsOn
                ? (widget.breath + _breath.value * 0.7).clamp(0.0, 1.0)
                : widget.breath;
            final blink = math.max(widget.blink, _blink);
            final sway = _animationsOn
                ? math.sin(_breath.value * math.pi * 2) * 0.45 + widget.sway
                : widget.sway;
            return CustomPaint(
              painter: PlushPainter(
                look: widget.look,
                expression: widget.expression,
                pose: widget.pose,
                gaze: widget.gaze,
                mouthOpen: widget.mouthOpen,
                blink: blink,
                breath: breath,
                sway: sway,
                focus: widget.focus,
              ),
            );
          },
        ),
      ),
    );
  }
}
