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
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space3,
        vertical: KidTokens.space2 + 2,
      ),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
        border: Border.all(color: KidTokens.border),
        boxShadow: KidTokens.shadowSm,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: KidTokens.surfaceSky,
              shape: BoxShape.circle,
              border: Border.all(color: KidTokens.sky, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              '$level',
              style: theme.textTheme.titleSmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Level $level',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: KidTokens.cloud200,
                    color: KidTokens.sky,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          _StatPill(
            icon: Icons.monetization_on_rounded,
            value: '$coins',
            label: 'Coins',
            color: KidTokens.marigold700,
            background: KidTokens.surfaceMarigold,
          ),
          const SizedBox(width: 6),
          _StatPill(
            icon: Icons.local_fire_department_rounded,
            value: '$streak',
            label: 'Streak',
            color: KidTokens.coral700,
            background: KidTokens.surfaceCoral,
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
    return Semantics(
      label: '$label: $value',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: KidTokens.inkMuted,
                    fontWeight: FontWeight.w700,
                    fontSize: 9,
                    height: 1.05,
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
