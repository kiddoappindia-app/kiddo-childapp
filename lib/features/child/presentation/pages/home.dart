import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/base_card.dart';
import 'package:kiddo_shared/widgets/icon_button_gradient.dart';
import 'package:kiddo_shared/animations/reward_confetti.dart';
import 'package:kiddo_shared/theme/theme_switcher.dart';

/// Sample home screen demonstrating base widgets.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KidDo!'),
        actions: const [
          ThemeSwitcher(
          icon: Icons.brightness_6,
        ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseCard(
              child: Row(
                children: const [
                  Icon(Icons.star, color: KidTokens.marigold),
                  SizedBox(width: 8),
                  Text('Daily Tasks', style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: IconButtonGradient(
                icon: Icons.emoji_events,
                onPressed: () {},
                gradient: const RadialGradient(
                  colors: [KidTokens.marigold, KidTokens.coral],
                ),
                size: 60,
              ),
            ),
            const SizedBox(height: 20),
            const Center(
              child: RewardConfetti(width: 150, height: 150),
            ),
          ],
        ),
      ),
    );
  }
}
