import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Compact level / coins / streak strip for the child home screen.
class ChildStatsStrip extends StatelessWidget {
  const ChildStatsStrip({
    super.key,
    required this.level,
    required this.xp,
    required this.nextLevelXP,
    required this.coins,
    required this.streak,
  });

  final int level;
  final int xp;
  final int nextLevelXP;
  final int coins;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = nextLevelXP > 0 ? (xp / nextLevelXP).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(KidTokens.space4),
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
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: KidTokens.surfaceSky,
                  shape: BoxShape.circle,
                  border: Border.all(color: KidTokens.sky, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$level',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Level $level',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: KidTokens.midnight,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          '$xp / $nextLevelXP XP',
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: KidTokens.inkMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: KidTokens.cloud200,
                        color: KidTokens.sky,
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
              Expanded(
                child: _StatPill(
                  icon: Icons.monetization_on_rounded,
                  value: '$coins',
                  label: 'Coins',
                  color: KidTokens.marigold700,
                  background: KidTokens.surfaceMarigold,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _StatPill(
                  icon: Icons.local_fire_department_rounded,
                  value: '$streak',
                  label: 'Streak',
                  color: KidTokens.coral700,
                  background: KidTokens.surfaceCoral,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space2,
        vertical: KidTokens.space2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '$value $label',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
