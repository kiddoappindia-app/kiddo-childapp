import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/gamification/domain/entities/challenge_progress.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class ChallengeCard extends StatelessWidget {
  final ChallengeProgress challenge;

  const ChallengeCard({super.key, required this.challenge});

  @override
  Widget build(BuildContext context) {
    final timeLeft = challenge.timeRemaining;
    final timeLabel = timeLeft.isNegative
        ? 'Expired'
        : '${timeLeft.inHours}h ${timeLeft.inMinutes.remainder(60)}m';
    final color = _typeColor;
    final surface = _typeSurface;

    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Icon(_typeIcon, color: color, size: 20),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      challenge.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      challenge.type,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              QuestBadge(
                label: timeLabel,
                icon: Icons.schedule_rounded,
                color: timeLeft.isNegative
                    ? KidTokens.coral700
                    : KidTokens.inkMuted,
                background: timeLeft.isNegative
                    ? KidTokens.surfaceCoral
                    : KidTokens.background,
              ),
            ],
          ),
          if (challenge.description.isNotEmpty) ...[
            const SizedBox(height: KidTokens.space2),
            Text(
              challenge.description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: KidTokens.inkMuted,
                height: KidTokens.lineHeightNormal,
              ),
            ),
          ],
          const SizedBox(height: KidTokens.space3),
          Row(
            children: [
              Text(
                '${challenge.progress}/${challenge.target}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: QuestProgressBar(
                  value: challenge.progressFraction,
                  color: challenge.isCompleted ? KidTokens.leaf : color,
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space2),
          Wrap(
            spacing: KidTokens.space1,
            runSpacing: KidTokens.space1,
            children: [
              if (challenge.xpReward > 0)
                QuestBadge(
                  label: '${challenge.xpReward} XP',
                  icon: Icons.bolt_rounded,
                  color: KidTokens.sky700,
                  background: KidTokens.surfaceSky,
                ),
              if ((challenge.pointsReward ?? 0) > 0)
                QuestBadge(
                  label: '${challenge.pointsReward} pts',
                  icon: Icons.star_rounded,
                  color: KidTokens.marigold700,
                  background: KidTokens.surfaceMarigold,
                ),
              if ((challenge.coinsReward ?? 0) > 0)
                QuestBadge(
                  label: '${challenge.coinsReward} coins',
                  icon: Icons.monetization_on_rounded,
                  color: KidTokens.leaf700,
                  background: KidTokens.surfaceLeaf,
                ),
            ],
          ),
          if (challenge.canClaim) ...[
            const SizedBox(height: KidTokens.space3),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  context.read<GamificationProvider>().claimChallenge(
                    challenge.id,
                  );
                },
                icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                label: const Text('Claim reward'),
                style: FilledButton.styleFrom(
                  backgroundColor: KidTokens.leaf,
                  foregroundColor: KidTokens.white,
                  minimumSize: const Size(0, 42),
                ),
              ),
            ),
          ] else if (challenge.status == 'claimed') ...[
            const SizedBox(height: KidTokens.space2),
            const QuestBadge(
              label: 'Claimed',
              icon: Icons.check_circle_rounded,
              color: KidTokens.leaf700,
              background: KidTokens.surfaceLeaf,
            ),
          ],
        ],
      ),
    );
  }

  IconData get _typeIcon {
    switch (challenge.type) {
      case 'daily':
        return Icons.today_rounded;
      case 'weekly':
        return Icons.date_range_rounded;
      case 'monthly':
        return Icons.calendar_month_rounded;
      case 'seasonal':
        return Icons.ac_unit_rounded;
      default:
        return Icons.flag_rounded;
    }
  }

  Color get _typeColor {
    switch (challenge.type) {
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

  Color get _typeSurface {
    switch (challenge.type) {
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
