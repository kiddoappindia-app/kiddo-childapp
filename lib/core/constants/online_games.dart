import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// A third-party browser game available inside the child app.
class OnlineGame {
  final String title;
  final String subtitle;
  final String provider;
  final Color color;
  final IconData icon;
  final String url;
  final String rewardEndpoint;
  final int rewardPoints;

  const OnlineGame({
    required this.title,
    required this.subtitle,
    required this.provider,
    required this.color,
    required this.icon,
    required this.url,
    required this.rewardEndpoint,
    required this.rewardPoints,
  });
}

/// Single source for the online-game list and its third-party URLs.
class OnlineGamesCatalog {
  OnlineGamesCatalog._();

  static const List<OnlineGame> games = [
    OnlineGame(
      title: 'Lichess Chess',
      subtitle: 'Play free chess against the computer or solve puzzles.',
      provider: 'lichess.org',
      color: KidTokens.surfaceSky,
      icon: Icons.emoji_events_rounded,
      url: 'https://lichess.org/',
      rewardEndpoint: '/games/chess/reward',
      rewardPoints: 15,
    ),
    OnlineGame(
      title: 'Memory Games',
      subtitle: 'Matching and memory challenges made for kids.',
      provider: 'memozor.com',
      color: KidTokens.surfaceLeaf,
      icon: Icons.grid_view_rounded,
      url: 'https://www.memozor.com/memory-games/for-kids/',
      rewardEndpoint: '/games/memory/reward',
      rewardPoints: 10,
    ),
    OnlineGame(
      title: 'Math Games',
      subtitle: 'Free browser math games for quick practice and play.',
      provider: 'mathgames.org',
      color: KidTokens.surfaceMarigold,
      icon: Icons.calculate_rounded,
      url: 'https://www.mathgames.org/',
      rewardEndpoint: '/games/math/reward',
      rewardPoints: 12,
    ),
    OnlineGame(
      title: 'Jigsaw Puzzles',
      subtitle: 'Relax with free online jigsaw puzzles and picture games.',
      provider: 'puzzlefactory.com',
      color: KidTokens.surfaceCoral,
      icon: Icons.extension_rounded,
      url: 'https://puzzlefactory.com/',
      rewardEndpoint: '/games/puzzle/reward',
      rewardPoints: 9,
    ),
  ];
}
