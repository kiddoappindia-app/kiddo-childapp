import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/gamification/domain/entities/player_progress.dart';

class LevelProgressCard extends StatelessWidget {
  final PlayerProgress progress;

  const LevelProgressCard({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level ${progress.level}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      progress.title,
                      style: TextStyle(fontSize: 14, color: KidTokens.inkMuted),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${progress.xp} XP',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${progress.xpToNextLevel} to next level',
                      style: TextStyle(fontSize: 12, color: KidTokens.inkMuted),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress.levelProgress,
                minHeight: 14,
                backgroundColor: KidTokens.cloud200,
                color: KidTokens.sky,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
