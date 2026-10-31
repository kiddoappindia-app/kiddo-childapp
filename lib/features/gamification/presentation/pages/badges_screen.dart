import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/widgets/badge_card.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, _) {
        final badges = provider.badges;
        final grouped = _groupByRarity(badges);
        final rarityOrder = ['legendary', 'epic', 'rare', 'common'];
        final sortedKeys = grouped.keys.toList()
          ..sort(
            (a, b) => rarityOrder.indexOf(a).compareTo(rarityOrder.indexOf(b)),
          );

        return Scaffold(
          appBar: AppBar(title: const Text('Badges')),
          body: ListView(
            padding: const EdgeInsets.all(KidTokens.space4),
            children: [
              const QuestPageHeader(
                eyebrow: 'Sticker book',
                title: 'Badges',
                subtitle: 'Small marks for big moments.',
              ),
              const SizedBox(height: KidTokens.space4),
              _buildSummaryRow(context, provider),
              if (badges.isEmpty) ...[
                const SizedBox(height: KidTokens.space4),
                const QuestEmptyState(
                  icon: Icons.military_tech_rounded,
                  title: 'No badges yet',
                  message:
                      'Finish quests and challenges to collect your first badge.',
                  color: KidTokens.leaf700,
                  background: KidTokens.surfaceLeaf,
                ),
              ],
              for (final rarity in sortedKeys) ...[
                const SizedBox(height: KidTokens.space5),
                QuestSectionTitle(
                  title: _rarityTitle(rarity),
                  trailing: QuestBadge(
                    label: '${grouped[rarity]!.length}',
                    color: _rarityColor(rarity),
                    background: _raritySurface(rarity),
                  ),
                ),
                const SizedBox(height: KidTokens.space2),
                Wrap(
                  spacing: KidTokens.space2,
                  runSpacing: KidTokens.space2,
                  children: grouped[rarity]!
                      .map((badge) => BadgeCard(badge: badge))
                      .toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Map<String, List> _groupByRarity(List badges) {
    final map = <String, List>{};
    for (final badge in badges) {
      map.putIfAbsent(badge.rarity, () => []).add(badge);
    }
    return map;
  }

  Widget _buildSummaryRow(BuildContext context, GamificationProvider provider) {
    final unlocked = provider.unlockedBadgeCount;
    final total = provider.badges.length;
    final ratio = total == 0 ? 0.0 : unlocked / total;

    return QuestSurface(
      color: KidTokens.surfaceLeaf,
      borderColor: KidTokens.leaf.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: KidTokens.leaf,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.military_tech_rounded,
                  color: KidTokens.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Text(
                  '$unlocked of $total badges',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          QuestProgressBar(
            value: ratio,
            color: KidTokens.leaf,
            backgroundColor: KidTokens.card,
            height: 9,
          ),
        ],
      ),
    );
  }

  String _rarityTitle(String rarity) {
    switch (rarity) {
      case 'legendary':
        return 'Legendary';
      case 'epic':
        return 'Epic';
      case 'rare':
        return 'Rare';
      default:
        return 'Common';
    }
  }

  Color _rarityColor(String rarity) {
    switch (rarity) {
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

  Color _raritySurface(String rarity) {
    switch (rarity) {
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
