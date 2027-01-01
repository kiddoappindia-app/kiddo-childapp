import 'package:flutter/material.dart';
import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: AppBar(title: const Text('Games')),
      body: GamesHubBody(
        onOpen: (route) => Navigator.pushNamed(context, route),
      ),
    );
  }
}

/// Testable games entry point list.
class GamesHubBody extends StatelessWidget {
  const GamesHubBody({
    super.key,
    required this.onOpen,
    this.points = 0,
    this.streak = 0,
  });

  /// Kept for call-site compatibility; the hub no longer shows stat clutter.
  final int points;
  final int streak;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        KidTokens.space4,
        KidTokens.space4,
        KidTokens.space4,
        KidTokens.space8,
      ),
      children: [
        QuestSurface(
          color: KidTokens.surfaceSky,
          borderColor: KidTokens.sky.withValues(alpha: 0.35),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: KidTokens.card,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: const Icon(
                  Icons.sports_esports_rounded,
                  color: KidTokens.sky700,
                  size: 26,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pick a game',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Play, learn and earn points!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: KidTokens.inkMuted,
                        height: KidTokens.lineHeightNormal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: KidTokens.space5),
        const QuestSectionTitle(
          title: 'Skill builders',
          subtitle: 'Quick games with KidDo points.',
        ),
        const SizedBox(height: KidTokens.space3),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = KidTokens.space3;
            final columns = constraints.maxWidth >= 620 ? 3 : 2;
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                GameEntryCard(
                  width: width,
                  title: 'Chess',
                  subtitle: 'Strategy master',
                  icon: Icons.grid_on_rounded,
                  color: KidTokens.sky700,
                  surface: KidTokens.surfaceSky,
                  route: AppRoutes.chess,
                  onTap: onOpen,
                ),
                GameEntryCard(
                  width: width,
                  title: 'Memory',
                  subtitle: 'Mind sharpener',
                  icon: Icons.psychology_rounded,
                  color: KidTokens.leaf700,
                  surface: KidTokens.surfaceLeaf,
                  route: AppRoutes.memoryMatch,
                  onTap: onOpen,
                ),
                GameEntryCard(
                  width: width,
                  title: 'Math Blitz',
                  subtitle: 'Number sprint',
                  icon: Icons.calculate_rounded,
                  color: KidTokens.marigold700,
                  surface: KidTokens.surfaceMarigold,
                  route: AppRoutes.mathBlitz,
                  onTap: onOpen,
                ),
                GameEntryCard(
                  width: width,
                  title: 'Pattern Tap',
                  subtitle: 'Focus flow',
                  icon: Icons.touch_app_rounded,
                  color: KidTokens.coral700,
                  surface: KidTokens.surfaceCoral,
                  route: AppRoutes.patternTap,
                  onTap: onOpen,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class GameEntryCard extends StatelessWidget {
  const GameEntryCard({
    super.key,
    required this.width,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.surface,
    required this.route,
    required this.onTap,
    this.wide = false,
  });

  final double width;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color surface;
  final String route;
  final ValueChanged<String> onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: QuestSurface(
        onTap: () => onTap(route),
        padding: const EdgeInsets.all(KidTokens.space4),
        child: wide
            ? Row(
                children: [
                  _GameIcon(icon: icon, color: color, surface: surface),
                  const SizedBox(width: KidTokens.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: KidTokens.midnight,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: KidTokens.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: KidTokens.inkMuted,
                    size: 18,
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _GameIcon(icon: icon, color: color, surface: surface),
                  const SizedBox(height: KidTokens.space3),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: KidTokens.midnight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GameIcon extends StatelessWidget {
  const _GameIcon({
    required this.icon,
    required this.color,
    required this.surface,
  });

  final IconData icon;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
      ),
      child: Icon(icon, color: color, size: 23),
    );
  }
}
