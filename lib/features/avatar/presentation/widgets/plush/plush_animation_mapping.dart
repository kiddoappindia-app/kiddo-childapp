import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

/// Maps the avatar animation catalogue onto the rig's behaviour surface.
///
/// The studio, the dashboard adapter, and a future companion controller all use
/// this one mapping, so an animation can never mean two different poses.
PlushExpression expressionForAnimation(AvatarAnimation anim) {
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

PlushPose poseForAnimation(AvatarAnimation anim) {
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
    case AvatarAnimation.point:
    case AvatarAnimation.thumbsUp:
    case AvatarAnimation.sit:
      return PlushPose.idle;
  }
}
