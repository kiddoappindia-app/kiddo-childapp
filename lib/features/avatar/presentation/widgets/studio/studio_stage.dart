import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

/// The stage where the child's companion stands.
///
/// Plain values only, so the studio test can mount it without providers.
class StudioStage extends StatelessWidget {
  const StudioStage({
    super.key,
    required this.look,
    required this.name,
    required this.onTapAvatar,
    required this.onChangeBase,
    this.expression = PlushExpression.smile,
    this.pose = PlushPose.idle,
    this.height = 200,
    this.animate = true,
  });

  final PlushLook look;
  final String name;
  final VoidCallback onTapAvatar;
  final VoidCallback onChangeBase;
  final PlushExpression expression;
  final PlushPose pose;
  final double height;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: KidTokens.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: KidTokens.cloud300),
          boxShadow: [
            BoxShadow(
              color: KidTokens.midnight.withValues(alpha: 0.06),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final avatarSize = math.min(
              height * 0.78,
              constraints.maxWidth * 0.62,
            );
            return Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 14,
                  left: constraints.maxWidth * 0.16,
                  right: constraints.maxWidth * 0.16,
                  bottom: 46,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: KidTokens.surfaceMarigold,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(constraints.maxWidth * 0.32),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  right: 28,
                  bottom: 38,
                  child: Container(
                    height: 18,
                    decoration: BoxDecoration(
                      color: KidTokens.surfaceSky,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  child: GestureDetector(
                    onTap: onTapAvatar,
                    behavior: HitTestBehavior.opaque,
                    child: PlushAvatarView(
                      look: look,
                      size: avatarSize,
                      expression: expression,
                      pose: pose,
                      animate: animate,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                    decoration: BoxDecoration(
                      color: KidTokens.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: KidTokens.cloud300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontFamily: KidTokens.fontDisplay,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: KidTokens.midnight,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 1,
                          height: 14,
                          color: KidTokens.cloud300,
                        ),
                        TextButton(
                          onPressed: onChangeBase,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            tapTargetSize: MaterialTapTargetSize.padded,
                            foregroundColor: KidTokens.sky700,
                          ),
                          child: const Text(
                            'Change',
                            style: TextStyle(
                              fontFamily: KidTokens.fontBody,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
