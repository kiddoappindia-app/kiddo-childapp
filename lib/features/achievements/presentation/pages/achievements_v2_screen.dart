import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/achievements/presentation/controllers/child_achievement_provider.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_shared/models/achievement_v2.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class AchievementsV2Screen extends StatefulWidget {
  const AchievementsV2Screen({super.key});

  @override
  State<AchievementsV2Screen> createState() => _AchievementsV2ScreenState();
}

class _AchievementsV2ScreenState extends State<AchievementsV2Screen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    final childId = context.read<AuthProvider>().user?.id;
    if (childId != null) {
      await context.read<ChildAchievementProvider>().loadAchievements(childId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: Consumer<ChildAchievementProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const QuestLoading(message: 'Gathering your trophiesâ€¦');
          }
          if (provider.error != null) {
            return Padding(
              padding: const EdgeInsets.all(KidTokens.space4),
              child: QuestErrorState(
                title: 'Your trophies are hiding',
                message: 'Check your connection, then try again.',
                onRetry: _reload,
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(KidTokens.space4),
              children: [
                const QuestPageHeader(
                  eyebrow: 'Trophy trail',
                  title: 'Achievements',
                  subtitle:
                      'Every quest leaves a mark. Claim your latest stickers.',
                ),
                if (provider.unclaimed.isNotEmpty) ...[
                  const SizedBox(height: KidTokens.space5),
                  _buildUnclaimedSection(provider),
                ],
                const SizedBox(height: KidTokens.space5),
                _buildAchievementGrid(provider.achievements),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUnclaimedSection(ChildAchievementProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QuestSectionTitle(
          title: 'Ready to claim',
          subtitle:
              '${provider.unclaimedCount} reward${provider.unclaimedCount == 1 ? '' : 's'} waiting',
          trailing: const QuestBadge(
            label: 'Claim now',
            icon: Icons.card_giftcard_rounded,
            color: KidTokens.marigold700,
            background: KidTokens.surfaceMarigold,
          ),
        ),
        const SizedBox(height: KidTokens.space3),
        SizedBox(
          height: 138,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: provider.unclaimed.length,
            separatorBuilder: (_, _) => const SizedBox(width: KidTokens.space3),
            itemBuilder: (context, index) =>
                _buildUnclaimedCard(provider.unclaimed[index], provider),
          ),
        ),
      ],
    );
  }

  Widget _buildUnclaimedCard(
    ChildAchievement achievement,
    ChildAchievementProvider provider,
  ) {
    final definition = achievement.definition;
    return SizedBox(
      width: 176,
      child: QuestSurface(
        color: KidTokens.surfaceMarigold,
        borderColor: KidTokens.marigold.withValues(alpha: 0.45),
        onTap: () => _claimAchievement(achievement, provider),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: KidTokens.marigold,
                    borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: KidTokens.midnight,
                    size: 20,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.touch_app_rounded,
                  size: 16,
                  color: KidTokens.marigold700,
                ),
              ],
            ),
            const SizedBox(height: KidTokens.space2),
            Expanded(
              child: Text(
                definition?.title ?? 'Achievement',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              'Tap to claim',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: KidTokens.marigold700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementGrid(List<ChildAchievement> achievements) {
    if (achievements.isEmpty) {
      return const QuestEmptyState(
        icon: Icons.emoji_events_rounded,
        title: 'No achievements yet',
        message: 'Complete quests to earn your first achievement sticker.',
        color: KidTokens.marigold700,
        background: KidTokens.surfaceMarigold,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QuestSectionTitle(
          title: 'All achievements',
          subtitle: '${achievements.length} stickers on the trail',
        ),
        const SizedBox(height: KidTokens.space3),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 130,
            mainAxisSpacing: KidTokens.space2,
            crossAxisSpacing: KidTokens.space2,
            childAspectRatio: 0.78,
          ),
          itemCount: achievements.length,
          itemBuilder: (context, index) =>
              _buildAchievementBadge(achievements[index]),
        ),
      ],
    );
  }

  Widget _buildAchievementBadge(ChildAchievement achievement) {
    final definition = achievement.definition;
    final color = _tierColor(definition?.tier);
    final surface = _tierSurface(definition?.tier);

    return QuestSurface(
      padding: const EdgeInsets.all(KidTokens.space2),
      borderColor: color.withValues(alpha: 0.4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: surface,
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Icon(Icons.military_tech_rounded, color: color, size: 23),
          ),
          const SizedBox(height: KidTokens.space1),
          Expanded(
            child: Text(
              definition?.title ?? '',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w700,
                letterSpacing: KidTokens.trackingNormal,
              ),
            ),
          ),
          QuestBadge(
            label: definition?.tier ?? 'common',
            color: color,
            background: surface,
          ),
        ],
      ),
    );
  }

  Color _tierColor(String? tier) {
    switch (tier) {
      case 'bronze':
        return KidTokens.marigold700;
      case 'silver':
        return KidTokens.inkMuted;
      case 'gold':
        return KidTokens.marigold700;
      case 'diamond':
        return KidTokens.sky700;
      case 'legendary':
        return KidTokens.coral700;
      default:
        return KidTokens.inkMuted;
    }
  }

  Color _tierSurface(String? tier) {
    switch (tier) {
      case 'bronze':
      case 'gold':
        return KidTokens.surfaceMarigold;
      case 'diamond':
        return KidTokens.surfaceSky;
      case 'legendary':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.background;
    }
  }

  void _claimAchievement(
    ChildAchievement achievement,
    ChildAchievementProvider provider,
  ) async {
    try {
      await provider.claimAchievement(achievement.id);
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Achievement unlocked!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 48,
                color: KidTokens.marigold700,
              ),
              const SizedBox(height: KidTokens.space3),
              Text(
                achievement.definition?.title ?? '',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: KidTokens.space2),
              Text(
                '+${achievement.definition?.rewardCoins ?? 0} coins Â· '
                '+${achievement.definition?.rewardXp ?? 0} XP',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: KidTokens.inkMuted),
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Great!'),
            ),
          ],
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not claim this achievement: $error')),
        );
      }
    }
  }
}
