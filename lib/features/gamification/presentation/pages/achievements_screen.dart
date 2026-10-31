import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/widgets/achievement_card.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, _) {
        final achievements = provider.achievements;

        return Scaffold(
          appBar: AppBar(title: const Text('Achievements')),
          body: achievements.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildSummaryRow(provider),
                    const SizedBox(height: 16),
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'No achievements loaded',
                          style: TextStyle(color: KidTokens.inkMuted),
                        ),
                      ),
                    ),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: achievements.length + 1,
                  itemBuilder: (_, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildSummaryRow(provider),
                      );
                    }
                    return AchievementCard(achievement: achievements[i - 1]);
                  },
                ),
        );
      },
    );
  }

  Widget _buildSummaryRow(GamificationProvider provider) {
    final unlocked = provider.unlockedAchievementCount;
    final total = provider.achievements.length;
    final fraction = total > 0 ? unlocked / total : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              '$unlocked / $total Achievements',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 12,
                backgroundColor: KidTokens.cloud200,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
