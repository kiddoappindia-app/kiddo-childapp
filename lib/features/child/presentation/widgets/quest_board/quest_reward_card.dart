import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/reward.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// A reward on the child's shelf. The redeem action is full-width so it never
/// collides with the cost pill on a 320 px phone.
class QuestRewardCard extends StatelessWidget {
  const QuestRewardCard({
    super.key,
    required this.reward,
    required this.points,
    required this.onRedeem,
  });

  final Reward reward;
  final int points;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canAfford = points >= reward.pointsCost;
    final missing = (reward.pointsCost - points)
        .clamp(0, reward.pointsCost)
        .toInt();

    return Semantics(
      container: true,
      label: QuestBoardCopy.rewardSemantics(reward.title, reward.pointsCost),
      child: Container(
        padding: const EdgeInsets.all(KidTokens.space3),
        decoration: BoxDecoration(
          color: KidTokens.card,
          borderRadius: BorderRadius.circular(KidTokens.radiusXl),
          border: Border.all(color: KidTokens.border),
          boxShadow: KidTokens.shadowSm,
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
                    color: KidTokens.surfaceMarigold,
                    borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                  ),
                  child: const Icon(
                    Icons.card_giftcard_rounded,
                    color: KidTokens.marigold700,
                    size: 21,
                  ),
                ),
                const SizedBox(width: KidTokens.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reward.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: KidTokens.midnight,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (reward.description.trim().isNotEmpty)
                        Text(
                          reward.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: KidTokens.inkMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KidTokens.space3),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KidTokens.space2,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: KidTokens.surfaceMarigold,
                    borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: KidTokens.marigold700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        QuestBoardCopy.pointsShort(reward.pointsCost),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: KidTokens.marigold700,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: KidTokens.space2),
                if (canAfford)
                  Text(
                    QuestBoardCopy.redeem,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: KidTokens.leaf700,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: KidTokens.space2),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: canAfford ? onRedeem : null,
                style: FilledButton.styleFrom(
                  backgroundColor: KidTokens.marigold,
                  foregroundColor: KidTokens.midnight,
                  disabledBackgroundColor: KidTokens.cloud200,
                  disabledForegroundColor: KidTokens.inkMuted,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: KidTokens.space4,
                  ),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Text(
                  canAfford
                      ? QuestBoardCopy.redeem
                      : QuestBoardCopy.needMorePoints(missing),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
