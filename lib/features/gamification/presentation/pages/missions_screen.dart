import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/gamification/domain/entities/mission.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class MissionsScreen extends StatelessWidget {
  const MissionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, _) {
        final missions = provider.missions;
        return Scaffold(
          appBar: AppBar(title: const Text('Missions')),
          body: missions.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(KidTokens.space4),
                  children: const [
                    QuestPageHeader(
                      eyebrow: 'Trailhead',
                      title: 'Missions',
                      subtitle: 'Longer routes with bigger rewards.',
                    ),
                    SizedBox(height: KidTokens.space5),
                    QuestEmptyState(
                      icon: Icons.route_rounded,
                      title: 'No missions available',
                      message:
                          'New missions will appear here as your adventure grows.',
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(KidTokens.space4),
                  children: [
                    const QuestPageHeader(
                      eyebrow: 'Trailhead',
                      title: 'Missions',
                      subtitle: 'Longer routes with bigger rewards.',
                    ),
                    const SizedBox(height: KidTokens.space4),
                    ...missions.map(
                      (mission) =>
                          _buildMissionCard(context, mission, provider),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildMissionCard(
    BuildContext context,
    Mission mission,
    GamificationProvider provider,
  ) {
    final color = mission.isCompleted
        ? KidTokens.leaf700
        : mission.canStart
        ? KidTokens.sky700
        : KidTokens.inkMuted;
    final surface = mission.isCompleted
        ? KidTokens.surfaceLeaf
        : mission.canStart
        ? KidTokens.surfaceSky
        : KidTokens.background;
    final icon = mission.isCompleted
        ? Icons.check_circle_rounded
        : mission.canStart
        ? Icons.flag_rounded
        : Icons.lock_rounded;

    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space3),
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
                  color: surface,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (mission.description.isNotEmpty)
                      Text(
                        mission.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: KidTokens.inkMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              QuestBadge(
                label: mission.isCompleted
                    ? 'Done'
                    : mission.canStart
                    ? 'Ready'
                    : 'Locked',
                icon: icon,
                color: color,
                background: surface,
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          Wrap(
            spacing: KidTokens.space1,
            runSpacing: KidTokens.space1,
            children: [
              if (mission.xpReward > 0)
                QuestBadge(
                  label: '${mission.xpReward} XP',
                  icon: Icons.bolt_rounded,
                  color: KidTokens.sky700,
                  background: KidTokens.surfaceSky,
                ),
              if ((mission.pointsReward ?? 0) > 0)
                QuestBadge(
                  label: '${mission.pointsReward} pts',
                  icon: Icons.star_rounded,
                  color: KidTokens.marigold700,
                  background: KidTokens.surfaceMarigold,
                ),
              if ((mission.coinsReward ?? 0) > 0)
                QuestBadge(
                  label: '${mission.coinsReward} coins',
                  icon: Icons.monetization_on_rounded,
                  color: KidTokens.leaf700,
                  background: KidTokens.surfaceLeaf,
                ),
            ],
          ),
          if (!mission.isCompleted && mission.canStart) ...[
            const SizedBox(height: KidTokens.space3),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => provider.completeMission(mission.id),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                child: const Text('Complete mission'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
