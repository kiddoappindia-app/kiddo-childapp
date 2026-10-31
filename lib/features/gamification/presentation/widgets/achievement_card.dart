import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/gamification/domain/entities/achievement.dart';

class AchievementCard extends StatelessWidget {
  final Achievement achievement;

  const AchievementCard({super.key, required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          achievement.isUnlocked
              ? Icons.emoji_events
              : Icons.emoji_events_outlined,
          color: achievement.isUnlocked ? _tierColor() : KidTokens.inkMuted,
          size: 36,
        ),
        title: Text(
          achievement.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: achievement.isUnlocked ? null : KidTokens.inkMuted,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (achievement.description.isNotEmpty)
              Text(
                achievement.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  '${achievement.progress}/${achievement.target}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: achievement.progressFraction,
                      minHeight: 6,
                      color: achievement.isUnlocked
                          ? _tierColor()
                          : KidTokens.sky700,
                      backgroundColor: KidTokens.cloud200,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: achievement.isUnlocked
            ? Chip(
                label: Text(
                  achievement.tierLabel,
                  style: const TextStyle(fontSize: 11, color: KidTokens.white),
                ),
                backgroundColor: _tierColor(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              )
            : null,
        onTap: () => _showDetail(context),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events, size: 64, color: _tierColor()),
            const SizedBox(height: 16),
            Text(
              achievement.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(achievement.description, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (achievement.isUnlocked)
              const Chip(
                label: Text(
                  'Unlocked',
                  style: TextStyle(color: KidTokens.white),
                ),
                backgroundColor: KidTokens.leaf700,
              )
            else ...[
              Text('Progress: ${achievement.progress}/${achievement.target}'),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: achievement.progressFraction,
                  minHeight: 10,
                  backgroundColor: KidTokens.cloud200,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (achievement.xpReward > 0)
                  _rewardChip('${achievement.xpReward} XP'),
                if (achievement.pointsReward != null)
                  _rewardChip('${achievement.pointsReward} Pts'),
                if (achievement.coinsReward != null)
                  _rewardChip('${achievement.coinsReward} RC'),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _rewardChip(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Chip(label: Text(label, style: const TextStyle(fontSize: 12))),
    );
  }

  Color _tierColor() {
    switch (achievement.tier) {
      case 'platinum':
        return KidTokens.sky700;
      case 'gold':
        return KidTokens.marigold700;
      case 'silver':
        return KidTokens.inkMuted;
      default:
        return KidTokens.marigold700;
    }
  }
}
