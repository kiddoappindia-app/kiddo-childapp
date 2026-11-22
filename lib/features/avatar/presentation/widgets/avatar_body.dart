import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_animation_mapping.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';

/// Provider-aware adapter kept for call sites outside the studio.
///
/// All drawing and animation mapping live in the plush package; this widget
/// only forwards the current avatar state.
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
      expression: expressionForAnimation(anim),
      pose: poseForAnimation(anim),
    );
  }
}
