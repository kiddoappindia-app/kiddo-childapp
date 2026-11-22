import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

/// Provider-aware adapter kept for the existing studio call site.
///
/// All drawing lives in `PlushAvatarView`; this widget only maps the current
/// avatar state and animation onto the rig's behaviour parameters.
class ModularAvatar extends StatelessWidget {
  final double size;
  final bool animate;

  const ModularAvatar({super.key, this.size = 200, this.animate = true});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final look = PlushLook.resolve(
      provider.baseConfig,
      provider.previewEquipped,
    );
    final anim = provider.animating
        ? provider.currentAnimation
        : AvatarAnimation.idle;
    return PlushAvatarView(
      look: look,
      size: size,
      animate: animate,
      expression: _expressionFor(anim),
      pose: _poseFor(anim),
    );
  }

  PlushExpression _expressionFor(AvatarAnimation anim) {
    switch (anim) {
      case AvatarAnimation.sad:
        return PlushExpression.sad;
      case AvatarAnimation.thinking:
      case AvatarAnimation.confused:
      case AvatarAnimation.facePalm:
        return PlushExpression.thinking;
      case AvatarAnimation.sleep:
        return PlushExpression.sleepy;
      case AvatarAnimation.laugh:
      case AvatarAnimation.happy:
      case AvatarAnimation.excited:
      case AvatarAnimation.celebrate:
      case AvatarAnimation.victory:
      case AvatarAnimation.highFive:
      case AvatarAnimation.clap:
      case AvatarAnimation.dance:
      case AvatarAnimation.jump:
      case AvatarAnimation.wave:
        return PlushExpression.joy;
      case AvatarAnimation.surprise:
        return PlushExpression.surprise;
      case AvatarAnimation.idle:
      case AvatarAnimation.blink:
      case AvatarAnimation.spin:
      case AvatarAnimation.walk:
      case AvatarAnimation.run:
      case AvatarAnimation.point:
      case AvatarAnimation.thumbsUp:
      case AvatarAnimation.stretch:
      case AvatarAnimation.sit:
      case AvatarAnimation.reading:
        return PlushExpression.smile;
    }
  }

  PlushPose _poseFor(AvatarAnimation anim) {
    switch (anim) {
      case AvatarAnimation.wave:
      case AvatarAnimation.highFive:
        return PlushPose.wave;
      case AvatarAnimation.celebrate:
      case AvatarAnimation.victory:
      case AvatarAnimation.clap:
      case AvatarAnimation.dance:
      case AvatarAnimation.jump:
      case AvatarAnimation.excited:
      case AvatarAnimation.stretch:
        return PlushPose.celebrate;
      case AvatarAnimation.thinking:
      case AvatarAnimation.confused:
      case AvatarAnimation.facePalm:
      case AvatarAnimation.reading:
        return PlushPose.think;
      case AvatarAnimation.sleep:
        return PlushPose.sleep;
      case AvatarAnimation.idle:
      case AvatarAnimation.blink:
      case AvatarAnimation.spin:
      case AvatarAnimation.walk:
      case AvatarAnimation.run:
      case AvatarAnimation.happy:
      case AvatarAnimation.sad:
      case AvatarAnimation.laugh:
      case AvatarAnimation.surprise:
      case AvatarAnimation.point:
      case AvatarAnimation.thumbsUp:
      case AvatarAnimation.sit:
        return PlushPose.idle;
    }
  }
}
