import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/widgets/level_progress_card.dart';
import 'package:kiddo_child/features/gamification/presentation/widgets/streak_indicator.dart';

class GamificationHub extends StatelessWidget {
  const GamificationHub({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, _) {
        if (provider.loading) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final progress = provider.progress;
        if (progress == null) {
          // Loading finished without progress data (offline / parse failure).
          // Show a static retry card instead of an endlessly spinning
          // indicator (which also makes integration tests' pumpAndSettle hang).
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "Couldn't load your progress",
                    style: TextStyle(
                      fontFamily: 'Quicksand',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => provider.initialize(),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: [
            LevelProgressCard(progress: progress),
            const SizedBox(height: 12),
            if (provider.streakInfo != null)
              StreakIndicator(streak: provider.streakInfo!),
            const SizedBox(height: 12),
            _statsRow(provider),
            const SizedBox(height: 12),
            if (provider.events.isNotEmpty) _eventsBanner(context, provider),
          ],
        );
      },
    );
  }

  Widget _statsRow(GamificationProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _statItem(
              Icons.emoji_events,
              '${provider.unlockedAchievementCount}',
              'Achievements',
            ),
            _statItem(
              Icons.military_tech,
              '${provider.unlockedBadgeCount}',
              'Badges',
            ),
            _statItem(
              Icons.flag,
              '${provider.activeChallengeCount}',
              'Challenges',
            ),
            _statItem(
              Icons.star,
              '${provider.progress?.points ?? 0}',
              'Points',
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24, color: KidTokens.sky700),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: KidTokens.inkMuted),
        ),
      ],
    );
  }

  Widget _eventsBanner(BuildContext context, GamificationProvider provider) {
    final activeEvents = provider.events.where((e) => e.isOngoing).toList();
    if (activeEvents.isEmpty) return const SizedBox.shrink();

    return Column(
      children: activeEvents.map((event) {
        return Card(
          color: KidTokens.surfaceSky,
          child: ListTile(
            leading: const Icon(Icons.celebration, color: KidTokens.sky700),
            title: Text(
              event.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${event.typeLabel} ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â ${event.multiplier}x',
            ),
          ),
        );
      }).toList(),
    );
  }
}
