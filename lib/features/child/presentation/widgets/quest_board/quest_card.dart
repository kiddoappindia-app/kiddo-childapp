import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

import 'quest_friendly_copy.dart';
import 'quest_task_style.dart';

/// A compact quest row on the child home screen.
///
/// Keeps only the useful information a kid needs: a friendly title, useful
/// badges (points, photo, recurring, due) and one clear action.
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
    final copy = QuestFriendlyCopy.forTask(task);
    final overdue = QuestTaskStyle.isOverdue(task);
    final rejected = QuestTaskStyle.isRejected(task);

    return Semantics(
      container: true,
      label: QuestBoardCopy.questSemantics(
        copy.title,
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
              top: 12,
              bottom: 12,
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
                KidTokens.space3,
                KidTokens.space2 + 2,
                KidTokens.space3,
                KidTokens.space2 + 2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: softSurface,
                          borderRadius: BorderRadius.circular(
                            KidTokens.radiusMd,
                          ),
                        ),
                        child: Icon(
                          categoryIcon,
                          color: strongAccent,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: KidTokens.space2),
                      Expanded(
                        child: Text(
                          copy.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: KidTokens.midnight,
                            fontWeight: FontWeight.w800,
                            height: KidTokens.lineHeightSnug,
                          ),
                        ),
                      ),
                      if (task.isActive) ...[
                        const SizedBox(width: KidTokens.space2),
                        _buildActionButton(theme),
                      ],
                    ],
                  ),
                  const SizedBox(height: KidTokens.space2),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MetaChip(
                        icon: Icons.star_rounded,
                        label: QuestBoardCopy.pointsShort(task.points),
                        color: KidTokens.marigold700,
                        background: KidTokens.surfaceMarigold,
                      ),
                      if (overdue)
                        _MetaChip(
                          icon: Icons.priority_high_rounded,
                          label: QuestTaskStyle.dueLabelFor(task),
                          color: KidTokens.coral700,
                          background: KidTokens.surfaceCoral,
                        )
                      else if (task.dueDate != null)
                        _MetaChip(
                          icon: Icons.schedule_rounded,
                          label: QuestTaskStyle.dueLabelFor(task),
                          color: KidTokens.sky700,
                          background: KidTokens.surfaceSky,
                        ),
                      if (rejected)
                        const _MetaChip(
                          icon: Icons.edit_note_rounded,
                          label: QuestBoardCopy.statusNeedsChanges,
                          color: KidTokens.coral700,
                          background: KidTokens.surfaceCoral,
                        ),
                      if (task.isRecurring)
                        _MetaChip(
                          icon: Icons.repeat_rounded,
                          label: QuestBoardCopy.recurringLabel(
                            task.recurrenceInterval,
                          ),
                          color: KidTokens.sky700,
                          background: KidTokens.surfaceSky,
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
                        const _MetaChip(
                          icon: Icons.photo_camera_rounded,
                          label: QuestBoardCopy.photoProofNeeded,
                          color: KidTokens.marigold700,
                          background: KidTokens.surfaceMarigold,
                        ),
                      if (!task.isActive) _buildStatusPill(theme),
                    ],
                  ),
                  if (task.isActive && QuestTaskStyle.isRejected(task))
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        QuestBoardCopy.rejectedHint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: KidTokens.coral700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(ThemeData theme) {
    final background = QuestTaskStyle.softSurfaceForTask(task);
    final foreground = QuestTaskStyle.strongAccentForTask(task);
    final label = completing
        ? QuestBoardCopy.completingQuest
        : task.requiresPhoto
        ? QuestBoardCopy.homeTakePhoto
        : QuestBoardCopy.completeQuest;
    return FilledButton.icon(
      onPressed: completing ? null : onComplete,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: KidTokens.cloud200,
        disabledForegroundColor: KidTokens.inkMuted,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      icon: completing
          ? const SizedBox(
              width: 13,
              height: 13,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: KidTokens.inkMuted,
              ),
            )
          : Icon(
              task.requiresPhoto
                  ? Icons.photo_camera_rounded
                  : Icons.check_rounded,
              size: 16,
            ),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }

  Widget _buildStatusPill(ThemeData theme) {
    final isDone = task.isDone;
    final accentStrong = QuestTaskStyle.strongAccentForTask(task);
    final surface = QuestTaskStyle.softSurfaceForTask(task);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDone ? Icons.verified_rounded : Icons.hourglass_top_rounded,
            size: 14,
            color: accentStrong,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              isDone
                  ? QuestBoardCopy.earnedPoints(task.points)
                  : QuestBoardCopy.waitingForApproval,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                letterSpacing: KidTokens.trackingNormal,
              ),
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
