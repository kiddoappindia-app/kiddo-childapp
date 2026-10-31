import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/gamification/domain/entities/streak_info.dart';

class StreakIndicator extends StatelessWidget {
  final StreakInfo streak;

  const StreakIndicator({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    Color color;
    if (streak.isBroken) {
      color = KidTokens.coral700;
    } else if (streak.isAtRisk) {
      color = KidTokens.marigold700;
    } else if (streak.currentStreak >= 7) {
      color = KidTokens.marigold700;
    } else if (streak.currentStreak >= 3) {
      color = KidTokens.leaf700;
    } else {
      color = KidTokens.inkMuted;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_fire_department, color: color, size: 32),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${streak.currentStreak}-day streak',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (streak.isAtRisk)
                  const Text(
                    'Complete today to keep it!',
                    style: TextStyle(
                      fontSize: 12,
                      color: KidTokens.marigold700,
                    ),
                  )
                else if (streak.isBroken)
                  const Text(
                    'Streak broken. Start again!',
                    style: TextStyle(fontSize: 12, color: KidTokens.coral700),
                  )
                else if (streak.streakBonus > 0)
                  Text(
                    '+${streak.streakBonus} streak bonus!',
                    style: const TextStyle(
                      fontSize: 12,
                      color: KidTokens.leaf700,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
