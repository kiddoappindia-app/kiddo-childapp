import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/streaks/presentation/controllers/child_streak_provider.dart';
import 'package:kiddo_shared/models/streak_v2.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class StreaksScreen extends StatefulWidget {
  const StreaksScreen({super.key});

  @override
  State<StreaksScreen> createState() => _StreaksScreenState();
}

class _StreaksScreenState extends State<StreaksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    final childId = context.read<AuthProvider>().user?.id;
    if (childId != null) {
      await context.read<ChildStreakProvider>().loadStreaks(childId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Streaks')),
      body: Consumer<ChildStreakProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const QuestLoading(message: 'Checking your fire…');
          }
          if (provider.error != null) {
            return Padding(
              padding: const EdgeInsets.all(KidTokens.space4),
              child: QuestErrorState(
                title: "Your streak didn't load",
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
                  eyebrow: 'Fire trail',
                  title: 'Streaks',
                  subtitle: 'Small daily sparks build a bright fire.',
                ),
                const SizedBox(height: KidTokens.space4),
                _buildStreakSummary(provider),
                const SizedBox(height: KidTokens.space5),
                _buildActiveStreaks(provider.streaks),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStreakSummary(ChildStreakProvider provider) {
    final activeStreaks = provider.streaks.where((s) => s.isActive).length;
    return QuestSurface(
      color: KidTokens.surfaceMarigold,
      borderColor: KidTokens.marigold.withValues(alpha: 0.4),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: KidTokens.marigold,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: KidTokens.midnight,
              size: 40,
            ),
          ),
          const SizedBox(height: KidTokens.space2),
          Text(
            '${provider.longestStreak}',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'day streak',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: KidTokens.marigold700,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: KidTokens.space4),
          Row(
            children: [
              Expanded(
                child: QuestStatTile(
                  icon: Icons.bolt_rounded,
                  value: '$activeStreaks',
                  label: 'Active',
                  color: KidTokens.leaf700,
                  background: KidTokens.surfaceLeaf,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: QuestStatTile(
                  icon: Icons.emoji_events_rounded,
                  value: '${provider.longestStreak}',
                  label: 'Longest',
                  color: KidTokens.marigold700,
                  background: KidTokens.surfaceMarigold,
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: QuestStatTile(
                  icon: Icons.route_rounded,
                  value: '${provider.streaks.length}',
                  label: 'Total',
                  color: KidTokens.sky700,
                  background: KidTokens.surfaceSky,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveStreaks(List<StreakV2> streaks) {
    if (streaks.isEmpty) {
      return const QuestEmptyState(
        icon: Icons.local_fire_department_rounded,
        title: 'No streaks yet',
        message: 'Complete daily tasks to light your first fire.',
        color: KidTokens.marigold700,
        background: KidTokens.surfaceMarigold,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuestSectionTitle(
          title: 'Your fires',
          subtitle: 'Keep each one glowing.',
        ),
        const SizedBox(height: KidTokens.space3),
        ...streaks.map((streak) => _buildStreakCard(streak)),
      ],
    );
  }

  Widget _buildStreakCard(StreakV2 streak) {
    final isOnFire = streak.currentCount >= 7;
    final isLegendary = streak.currentCount >= 30;
    final color = isLegendary
        ? KidTokens.marigold700
        : isOnFire
        ? KidTokens.coral700
        : streak.isActive
        ? KidTokens.sky700
        : KidTokens.inkMuted;
    final surface = isLegendary
        ? KidTokens.surfaceMarigold
        : isOnFire
        ? KidTokens.surfaceCoral
        : streak.isActive
        ? KidTokens.surfaceSky
        : KidTokens.background;

    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space3),
      borderColor: color.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Icon(
                  isOnFire
                      ? Icons.local_fire_department_rounded
                      : Icons.bolt_rounded,
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      streak.typeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      streak.isActive ? 'Active' : 'Broken',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: streak.isActive
                            ? KidTokens.leaf700
                            : KidTokens.coral700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              QuestBadge(
                label: isLegendary
                    ? 'Legendary'
                    : isOnFire
                    ? 'On fire'
                    : '${streak.currentCount} days',
                icon: Icons.local_fire_department_rounded,
                color: color,
                background: surface,
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          _buildStreakDots(streak),
          const SizedBox(height: KidTokens.space2),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Best: ${streak.longestCount} days',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ),
              Text(
                'Total: ${streak.totalCompletions}',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakDots(StreakV2 streak) {
    final today = DateTime.now();
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: List.generate(7, (index) {
        final date = today.subtract(Duration(days: 6 - index));
        final hasEntry = streak.history.any(
          (entry) =>
              entry.date.year == date.year &&
              entry.date.month == date.month &&
              entry.date.day == date.day &&
              entry.completed,
        );
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              children: [
                Container(
                  height: 26,
                  decoration: BoxDecoration(
                    color: hasEntry ? KidTokens.leaf : KidTokens.background,
                    borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                    border: Border.all(
                      color: hasEntry ? KidTokens.leaf : KidTokens.border,
                    ),
                  ),
                  child: hasEntry
                      ? const Icon(
                          Icons.check_rounded,
                          color: KidTokens.white,
                          size: 14,
                        )
                      : null,
                ),
                const SizedBox(height: 3),
                Text(
                  weekdays[date.weekday - 1],
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
