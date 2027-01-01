import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_painter.dart';

enum AvatarMomentKind { win, loss, draw }

/// Shows the child's companion after a quest or game outcome.
///
/// One shared moment keeps wins, losses, and draws consistent across the app.
Future<void> showAvatarMoment(
  BuildContext context, {
  required AvatarMomentKind kind,
  required String title,
  required String message,
  int points = 0,
  int? level,
  String? primaryLabel,
  VoidCallback? onPrimary,
  String? secondaryLabel,
  VoidCallback? onSecondary,
  bool animated = true,
}) {
  final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final useAnimation = animated && !reduceMotion;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Avatar moment',
    barrierColor: KidTokens.midnight900.withValues(alpha: 0.74),
    transitionDuration: useAnimation
        ? const Duration(milliseconds: 320)
        : Duration.zero,
    pageBuilder: (dialogContext, _, _) {
      final provider = dialogContext.read<AvatarProvider>();
      final baseId = provider.avatar?.baseAvatar ?? provider.previewBaseAvatar;
      final look = PlushLook.resolve(
        BaseAvatars.byId(baseId),
        provider.avatar?.equippedItems ?? provider.previewEquipped,
      );
      return AvatarMomentView(
        look: look,
        kind: kind,
        title: title,
        message: message,
        points: points,
        level: level,
        primaryLabel: primaryLabel,
        onPrimary: onPrimary,
        secondaryLabel: secondaryLabel,
        onSecondary: onSecondary,
        onClose: () => Navigator.pop(dialogContext),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      if (!useAnimation) return child;
      final curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
      );
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.9, end: 1.0).animate(curve),
          child: child,
        ),
      );
    },
  );
}

class AvatarMomentView extends StatelessWidget {
  const AvatarMomentView({
    super.key,
    required this.look,
    required this.kind,
    required this.title,
    required this.message,
    required this.onClose,
    this.points = 0,
    this.level,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final PlushLook look;
  final AvatarMomentKind kind;
  final String title;
  final String message;
  final VoidCallback onClose;
  final int points;
  final int? level;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  bool get _isWin => kind == AvatarMomentKind.win;

  PlushExpression get _expression {
    switch (kind) {
      case AvatarMomentKind.win:
        return PlushExpression.joy;
      case AvatarMomentKind.loss:
        return PlushExpression.sad;
      case AvatarMomentKind.draw:
        return PlushExpression.thinking;
    }
  }

  PlushPose get _pose {
    switch (kind) {
      case AvatarMomentKind.win:
        return PlushPose.celebrate;
      case AvatarMomentKind.loss:
        return PlushPose.idle;
      case AvatarMomentKind.draw:
        return PlushPose.think;
    }
  }

  Color get _accent => _isWin
      ? KidTokens.marigold
      : kind == AvatarMomentKind.draw
      ? KidTokens.sky
      : KidTokens.coral;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: KidTokens.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: KidTokens.cloud300),
            boxShadow: [
              BoxShadow(
                color: KidTokens.midnight.withValues(alpha: 0.22),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            _accent.withValues(alpha: 0.22),
                            _accent.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                    PlushAvatarView(
                      look: look,
                      expression: _expression,
                      pose: _pose,
                      size: 196,
                      animate: false,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: KidTokens.fontDisplay,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: KidTokens.midnight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: KidTokens.fontBody,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: KidTokens.inkMuted,
                  ),
                ),
                if (points > 0) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: KidTokens.surfaceMarigold,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      '+$points XP',
                      style: const TextStyle(
                        fontFamily: KidTokens.fontDisplay,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: KidTokens.marigold700,
                      ),
                    ),
                  ),
                ],
                if (level != null && level! > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: KidTokens.surfaceSky,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'LEVEL $level',
                      style: const TextStyle(
                        fontFamily: KidTokens.fontDisplay,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: KidTokens.sky700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      onClose();
                      onPrimary?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KidTokens.midnight,
                      foregroundColor: KidTokens.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      primaryLabel ?? (_isWin ? 'Collect' : 'Keep going'),
                      style: const TextStyle(
                        fontFamily: KidTokens.fontDisplay,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (secondaryLabel != null)
                  TextButton(
                    onPressed: () {
                      onClose();
                      onSecondary?.call();
                    },
                    child: Text(
                      secondaryLabel!,
                      style: const TextStyle(
                        fontFamily: KidTokens.fontBody,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: KidTokens.sky700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
