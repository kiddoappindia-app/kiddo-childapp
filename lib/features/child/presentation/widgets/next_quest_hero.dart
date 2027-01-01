import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

import 'quest_board/quest_friendly_copy.dart';
import 'quest_board/quest_task_style.dart';

/// Large "do this next" hero card for the first active quest of the day.
class NextQuestHero extends StatelessWidget {
  const NextQuestHero({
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
    final copy = QuestFriendlyCopy.forTask(task);
    final proofAttached = task.proofUrl?.isNotEmpty ?? false;
    final overdue = QuestTaskStyle.isOverdue(task);
    final rejected = QuestTaskStyle.isRejected(task);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KidTokens.space4),
      decoration: BoxDecoration(
        color: KidTokens.surfaceSky,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.sky.withValues(alpha: 0.45)),
        boxShadow: KidTokens.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: KidTokens.card,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Icon(
                  QuestTaskStyle.categoryIconFor(task.category),
                  color: KidTokens.sky700,
                  size: 24,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      QuestBoardCopy.homeNextQuest,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: KidTokens.sky700,
                        fontWeight: FontWeight.w800,
                        letterSpacing: KidTokens.trackingWide,
                      ),
                    ),
                    Text(
                      copy.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                        height: KidTokens.lineHeightSnug,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space2),
          Text(
            copy.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: KidTokens.inkMuted,
              height: KidTokens.lineHeightNormal,
            ),
          ),
          const SizedBox(height: KidTokens.space3),
          Wrap(
            spacing: KidTokens.space2,
            runSpacing: KidTokens.space2,
            children: [
              _HeroChip(
                icon: Icons.star_rounded,
                label: QuestBoardCopy.pointsShort(task.points),
                color: KidTokens.marigold700,
                background: KidTokens.surfaceMarigold,
              ),
              if (overdue)
                _HeroChip(
                  icon: Icons.priority_high_rounded,
                  label: QuestBoardCopy.statusOverdue,
                  color: KidTokens.coral700,
                  background: KidTokens.surfaceCoral,
                ),
              if (rejected)
                _HeroChip(
                  icon: Icons.edit_note_rounded,
                  label: QuestBoardCopy.statusNeedsChanges,
                  color: KidTokens.coral700,
                  background: KidTokens.surfaceCoral,
                ),
              if (proofAttached)
                _HeroChip(
                  icon: Icons.photo_library_rounded,
                  label: QuestBoardCopy.proofAttached,
                  color: KidTokens.leaf700,
                  background: KidTokens.surfaceLeaf,
                  onTap: onViewProof,
                )
              else if (task.requiresPhoto)
                const _HeroChip(
                  icon: Icons.photo_camera_rounded,
                  label: QuestBoardCopy.photoProofNeeded,
                  color: KidTokens.marigold700,
                  background: KidTokens.surfaceMarigold,
                ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: completing ? null : onComplete,
              style: FilledButton.styleFrom(
                backgroundColor: KidTokens.midnight,
                foregroundColor: KidTokens.white,
                disabledBackgroundColor: KidTokens.cloud300,
                disabledForegroundColor: KidTokens.inkMuted,
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                ),
                textStyle: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              icon: completing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      task.requiresPhoto
                          ? Icons.photo_camera_rounded
                          : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
              label: Text(
                completing
                    ? QuestBoardCopy.completingQuest
                    : task.requiresPhoto
                    ? QuestBoardCopy.homeTakePhoto
                    : QuestBoardCopy.homeLetsGo,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  const _HeroChip({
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
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      child: content,
    );
  }
}
