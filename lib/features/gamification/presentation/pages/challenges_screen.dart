import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/gamification/domain/entities/challenge_progress.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/widgets/challenge_card.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, _) {
        final challenges = provider.challenges;
        final groups = <(String, String, List<ChallengeProgress>)>[
          (
            'Seasonal',
            'seasonal',
            challenges
                .where((c) => c.type == 'seasonal' && !c.isExpired)
                .toList(),
          ),
          (
            'Monthly',
            'monthly',
            challenges
                .where((c) => c.type == 'monthly' && !c.isExpired)
                .toList(),
          ),
          (
            'Weekly',
            'weekly',
            challenges
                .where((c) => c.type == 'weekly' && !c.isExpired)
                .toList(),
          ),
          (
            'Daily',
            'daily',
            challenges.where((c) => c.type == 'daily' && !c.isExpired).toList(),
          ),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('Challenges')),
          body: ListView(
            padding: const EdgeInsets.all(KidTokens.space4),
            children: [
              const QuestPageHeader(
                eyebrow: 'Side quests',
                title: 'Challenges',
                subtitle: 'Extra goals with extra rewards.',
              ),
              if (challenges.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: KidTokens.space5),
                  child: QuestEmptyState(
                    icon: Icons.flag_rounded,
                    title: 'No active challenges',
                    message:
                        'New challenges appear here as your family adds them.',
                    color: KidTokens.sky700,
                    background: KidTokens.surfaceSky,
                  ),
                ),
              for (final group in groups)
                if (group.$3.isNotEmpty) ...[
                  const SizedBox(height: KidTokens.space5),
                  QuestSectionTitle(
                    title: group.$1,
                    trailing: QuestBadge(
                      label: '${group.$3.length}',
                      color: _typeColor(group.$2),
                      background: _typeSurface(group.$2),
                    ),
                  ),
                  const SizedBox(height: KidTokens.space2),
                  ...group.$3.map(
                    (challenge) => ChallengeCard(challenge: challenge),
                  ),
                ],
            ],
          ),
        );
      },
    );
  }

  static Color _typeColor(String type) {
    switch (type) {
      case 'daily':
        return KidTokens.leaf700;
      case 'weekly':
        return KidTokens.sky700;
      case 'monthly':
        return KidTokens.marigold700;
      case 'seasonal':
        return KidTokens.coral700;
      default:
        return KidTokens.inkMuted;
    }
  }

  static Color _typeSurface(String type) {
    switch (type) {
      case 'daily':
        return KidTokens.surfaceLeaf;
      case 'weekly':
        return KidTokens.surfaceSky;
      case 'monthly':
        return KidTokens.surfaceMarigold;
      case 'seasonal':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.background;
    }
  }
}
