import 'package:flutter/material.dart' hide Badge;
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/gamification/domain/entities/badge.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class BadgeCard extends StatelessWidget {
  final Badge badge;

  const BadgeCard({super.key, required this.badge});

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor();
    final surface = _raritySurface();

    return Semantics(
      button: true,
      label: '${badge.title}, ${badge.isUnlocked ? 'earned' : 'locked'}',
      child: GestureDetector(
        onTap: () => _showDetail(context),
        child: Container(
          width: 100,
          height: 122,
          padding: const EdgeInsets.all(KidTokens.space2),
          decoration: BoxDecoration(
            color: badge.isUnlocked ? surface : KidTokens.card,
            borderRadius: BorderRadius.circular(KidTokens.radiusLg),
            border: Border.all(
              color: badge.isUnlocked
                  ? color.withValues(alpha: 0.5)
                  : KidTokens.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badge.isUnlocked
                      ? color.withValues(alpha: 0.18)
                      : KidTokens.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  badge.isUnlocked
                      ? Icons.military_tech_rounded
                      : Icons.lock_rounded,
                  size: 24,
                  color: badge.isUnlocked ? color : KidTokens.inkMuted,
                ),
              ),
              const SizedBox(height: KidTokens.space1),
              Expanded(
                child: Text(
                  badge.title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: badge.isUnlocked
                        ? KidTokens.midnight
                        : KidTokens.inkMuted,
                    fontWeight: FontWeight.w700,
                    letterSpacing: KidTokens.trackingNormal,
                  ),
                ),
              ),
              if (badge.isUnlocked)
                Text(
                  badge.rarityLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(KidTokens.space6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _raritySurface(),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.military_tech_rounded,
                size: 36,
                color: _rarityColor(),
              ),
            ),
            const SizedBox(height: KidTokens.space3),
            Text(
              badge.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: KidTokens.space1),
            Text(
              badge.rarityLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: _rarityColor(),
                fontWeight: FontWeight.w700,
              ),
            ),
            if (badge.description.isNotEmpty) ...[
              const SizedBox(height: KidTokens.space3),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: KidTokens.inkMuted),
              ),
            ],
            const SizedBox(height: KidTokens.space4),
            QuestBadge(
              label: badge.isUnlocked ? 'Earned' : 'Locked',
              icon: badge.isUnlocked
                  ? Icons.check_circle_rounded
                  : Icons.lock_rounded,
              color: badge.isUnlocked ? KidTokens.leaf700 : KidTokens.inkMuted,
              background: badge.isUnlocked
                  ? KidTokens.surfaceLeaf
                  : KidTokens.background,
            ),
          ],
        ),
      ),
    );
  }

  Color _rarityColor() {
    switch (badge.rarity) {
      case 'legendary':
        return KidTokens.marigold700;
      case 'epic':
        return KidTokens.coral700;
      case 'rare':
        return KidTokens.sky700;
      default:
        return KidTokens.inkMuted;
    }
  }

  Color _raritySurface() {
    switch (badge.rarity) {
      case 'legendary':
        return KidTokens.surfaceMarigold;
      case 'epic':
        return KidTokens.surfaceCoral;
      case 'rare':
        return KidTokens.surfaceSky;
      default:
        return KidTokens.background;
    }
  }
}
