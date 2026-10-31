import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

import 'quest_task_style.dart';

/// A single quest ticket on the Quest Board.
///
/// Quest cards carry the title, subject, point value, due time, a sticker-like
/// status mark, a proof indicator, and the one primary action that matches the
/// lane (complete, wait, or celebrate).
class QuestCard extends StatelessWidget {
  const QuestCard({
    super.key,
    required this.task,
    required this.completing,
    required this.onComplete,
    this.onViewProof,
  });

  final Task task;
  final bool completing;
  final VoidCallback onComplete;
  final VoidCallback? onViewProof;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = QuestTaskStyle.accentForTask(task);
    final strongAccent = QuestTaskStyle.strongAccentForTask(task);
    final softSurface = QuestTaskStyle.softSurfaceForTask(task);
    final categoryIcon = QuestTaskStyle.categoryIconFor(task.category);
    final proofAttached = task.proofUrl?.isNotEmpty ?? false;

    return Semantics(
      container: true,
      label: QuestBoardCopy.questSemantics(
        task.title,
        task.category,
        task.points,
        QuestTaskStyle.statusLabelFor(task),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: KidTokens.card,
          borderRadius: BorderRadius.circular(KidTokens.radiusXl),
          border: Border.all(color: KidTokens.border),
          boxShadow: KidTokens.shadowSm,
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 14,
              bottom: 14,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(KidTokens.radiusFull),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KidTokens.space4,
                KidTokens.space3,
                KidTokens.space4,
                KidTokens.space3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: softSurface,
                          borderRadius: BorderRadius.circular(
                            KidTokens.radiusMd,
                          ),
                        ),
                        child: Icon(
                          categoryIcon,
                          color: strongAccent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: KidTokens.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: KidTokens.midnight,
                                fontWeight: FontWeight.w800,
                                height: KidTokens.lineHeightSnug,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              task.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: KidTokens.inkMuted,
                                letterSpacing: KidTokens.trackingWide,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (task.description.trim().isNotEmpty) ...[
                    const SizedBox(height: KidTokens.space2),
                    Text(
                      task.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: KidTokens.inkMuted,
                        height: KidTokens.lineHeightNormal,
                      ),
                    ),
                  ],
                  const SizedBox(height: KidTokens.space3),
                  Wrap(
                    spacing: KidTokens.space2,
                    runSpacing: KidTokens.space2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _StatusSticker(task: task),
                      _MetaChip(
                        icon: Icons.schedule_rounded,
                        label: QuestTaskStyle.dueLabelFor(task),
                        color: QuestTaskStyle.isOverdue(task)
                            ? KidTokens.coral700
                            : KidTokens.inkMuted,
                        background: QuestTaskStyle.isOverdue(task)
                            ? KidTokens.surfaceCoral
                            : KidTokens.background,
                      ),
                      _MetaChip(
                        icon: Icons.star_rounded,
                        label: QuestBoardCopy.pointsShort(task.points),
                        color: KidTokens.marigold700,
                        background: KidTokens.surfaceMarigold,
                      ),
                      if (proofAttached)
                        _MetaChip(
                          icon: Icons.photo_library_rounded,
                          label: QuestBoardCopy.proofAttached,
                          color: KidTokens.leaf700,
                          background: KidTokens.surfaceLeaf,
                          onTap: onViewProof,
                        )
                      else if (task.requiresPhoto)
                        _MetaChip(
                          icon: Icons.photo_camera_rounded,
                          label: QuestBoardCopy.photoProofNeeded,
                          color: KidTokens.marigold700,
                          background: KidTokens.surfaceMarigold,
                        ),
                    ],
                  ),
                  const SizedBox(height: KidTokens.space3),
                  _buildActionRow(context, theme, accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, ThemeData theme, Color accent) {
    if (task.isActive) {
      final foreground = QuestTaskStyle.foregroundOn(accent);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            QuestTaskStyle.isRejected(task)
                ? QuestBoardCopy.rejectedHint
                : QuestBoardCopy.earnPoints(task.points),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: QuestTaskStyle.isRejected(task)
                  ? KidTokens.coral700
                  : KidTokens.inkMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: KidTokens.space2),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: completing ? null : onComplete,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: foreground,
                disabledBackgroundColor: KidTokens.cloud200,
                disabledForegroundColor: KidTokens.inkMuted,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: KidTokens.space4,
                  vertical: KidTokens.space1,
                ),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              icon: completing
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: KidTokens.inkMuted,
                      ),
                    )
                  : const Icon(Icons.arrow_forward_rounded, size: 17),
              label: Text(
                completing
                    ? QuestBoardCopy.completingQuest
                    : QuestBoardCopy.completeQuest,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      );
    }

    final isDone = task.isDone;
    final accentStrong = QuestTaskStyle.strongAccentForTask(task);
    final surface = QuestTaskStyle.softSurfaceForTask(task);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space3,
        vertical: KidTokens.space2,
      ),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
      ),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.verified_rounded : Icons.hourglass_top_rounded,
            size: 17,
            color: accentStrong,
          ),
          const SizedBox(width: KidTokens.space2),
          Expanded(
            child: Text(
              isDone
                  ? QuestBoardCopy.earnedPoints(task.points)
                  : QuestBoardCopy.waitingForApproval,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: accentStrong,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSticker extends StatelessWidget {
  const _StatusSticker({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strongAccent = QuestTaskStyle.strongAccentForTask(task);
    final surface = QuestTaskStyle.softSurfaceForTask(task);

    return Transform.rotate(
      angle: -0.035,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 132),
        padding: const EdgeInsets.symmetric(
          horizontal: KidTokens.space2,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(9),
            topRight: Radius.circular(3),
            bottomLeft: Radius.circular(3),
            bottomRight: Radius.circular(9),
          ),
          border: Border.all(
            color: strongAccent.withValues(alpha: 0.55),
            width: 1.2,
          ),
          boxShadow: KidTokens.shadowSm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              QuestTaskStyle.iconForTask(task),
              size: 13,
              color: strongAccent,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                QuestTaskStyle.statusLabelFor(task),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: strongAccent,
                  fontWeight: FontWeight.w800,
                  letterSpacing: KidTokens.trackingNormal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space2,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: KidTokens.trackingNormal,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: '${QuestBoardCopy.proofPreviewTitle}: $label',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        child: content,
      ),
    );
  }
}
