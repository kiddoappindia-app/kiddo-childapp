import 'package:flutter/material.dart';
import 'package:kiddo_child/features/gamification/domain/entities/player_progress.dart';
import 'package:kiddo_shared/models/user.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Kid-facing profile summary used on the "Me" screen.
class ChildProfileHeader extends StatelessWidget {
  const ChildProfileHeader({
    super.key,
    required this.user,
    required this.coins,
    this.progress,
    this.avatar,
    this.onCustomize,
    this.onBadges,
  });

  final User? user;
  final int coins;
  final PlayerProgress? progress;
  final Widget? avatar;
  final VoidCallback? onCustomize;
  final VoidCallback? onBadges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = user?.firstName.isNotEmpty == true
        ? user!.firstName
        : 'Explorer';
    final initial = name[0].toUpperCase();
    final level = progress?.level ?? user?.level ?? 1;
    final xp = progress?.xp ?? user?.xp ?? 0;
    final nextLevelXP = progress?.nextLevelXP ?? 100;
    final title = progress?.title ?? 'Explorer';
    final streak = progress?.streak ?? user?.streak ?? 0;
    final badges = progress?.badges.unlocked ?? 0;
    final xpRatio = nextLevelXP > 0 ? (xp / nextLevelXP).clamp(0.0, 1.0) : 0.0;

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
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: KidTokens.surfaceSky,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: KidTokens.sky, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child:
                    avatar ??
                    Text(
                      initial,
                      style: theme.textTheme.headlineMedium?.copyWith(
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
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Level $level · $title',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: KidTokens.inkMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (onCustomize != null) ...[
                      const SizedBox(height: KidTokens.space2),
                      FilledButton.icon(
                        onPressed: onCustomize,
                        style: FilledButton.styleFrom(
                          backgroundColor: KidTokens.sky,
                          foregroundColor: KidTokens.midnight,
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(
                            horizontal: KidTokens.space3,
                          ),
                          textStyle: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        icon: const Icon(Icons.palette_rounded, size: 16),
                        label: const Text('Style'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          ClipRRect(
            borderRadius: BorderRadius.circular(KidTokens.radiusFull),
            child: LinearProgressIndicator(
              value: xpRatio,
              minHeight: 10,
              backgroundColor: KidTokens.cloud200,
              color: KidTokens.sky,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$xp / $nextLevelXP XP',
            style: theme.textTheme.labelSmall?.copyWith(
              color: KidTokens.inkMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: KidTokens.space3),
          Row(
            children: [
              Expanded(
                child: _ProfileStat(
                  icon: Icons.monetization_on_rounded,
                  value: '$coins',
                  label: 'Coins',
                  color: KidTokens.marigold700,
                  background: KidTokens.surfaceMarigold,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _ProfileStat(
                  icon: Icons.local_fire_department_rounded,
                  value: '$streak',
                  label: 'Streak',
                  color: KidTokens.coral700,
                  background: KidTokens.surfaceCoral,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _ProfileStat(
                  icon: Icons.military_tech_rounded,
                  value: '$badges',
                  label: 'Badges',
                  color: KidTokens.sky700,
                  background: KidTokens.surfaceSky,
                  onTap: onBadges,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.background,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Container(
      padding: const EdgeInsets.symmetric(
        vertical: KidTokens.space2,
        horizontal: 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: KidTokens.inkMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KidTokens.radiusMd),
      child: content,
    );
  }
}
