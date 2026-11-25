import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_shared/dialogs/kiddo_success_dialog.dart';
import 'package:kiddo_shared/widgets/kiddo_background.dart';
import 'package:kiddo_shared/widgets/kiddo_glass_card.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class PatternTapScreen extends StatefulWidget {
  const PatternTapScreen({super.key});

  @override
  State<PatternTapScreen> createState() => _PatternTapScreenState();
}

class _PatternTapScreenState extends State<PatternTapScreen> {
  final Random _random = Random();
  final List<int> _sequence = [];
  final List<int> _input = [];
  bool _showing = false;
  int _highlighted = -1;
  int _round = 0;
  bool _complete = false;
  bool _claiming = false;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  Future<void> _startGame() async {
    _sequence.clear();
    _input.clear();
    _round = 0;
    _complete = false;
    await _nextRound();
  }

  Future<void> _nextRound() async {
    _input.clear();
    _sequence.add(_random.nextInt(4));
    _round = _sequence.length;
    _showing = true;
    setState(() {});

    for (final step in _sequence) {
      await Future.delayed(const Duration(milliseconds: 450));
      if (!mounted) return;
      setState(() => _highlighted = step);
      await Future.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      setState(() => _highlighted = -1);
    }

    _showing = false;
    setState(() {});
  }

  Future<void> _tapPad(int value) async {
    if (_showing || _complete) return;

    setState(() => _input.add(value));
    final position = _input.length - 1;
    if (_sequence[position] != value) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wrong pattern. Try again.')),
      );
      await _startGame();
      return;
    }

    if (_input.length == _sequence.length) {
      if (_sequence.length >= 4) {
        setState(() => _complete = true);
        await _claimReward();
      } else {
        await _nextRound();
      }
    }
  }

  Future<void> _claimReward() async {
    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();
    if (_claiming) return;
    setState(() => _claiming = true);
    try {
      final response = await wallet.claimGameReward('/games/pattern/reward', {
        'score': _round,
        'moves': _sequence.length,
      });
      if (!mounted) return;
      await auth.refreshProfile();
      if (!mounted) return;

      final response_ = response ?? <String, dynamic>{};
      final pointsAwarded = response_['pointsAwarded'] ?? 0;
      final awarded = response_['awarded'] == true;
      final levelRaw = response_['level'];
      final level = levelRaw is num ? levelRaw.toInt() : null;

      // Completing a round advances the profile level; refresh the dashboard
      // card so the new level is visible on the way back.
      context.read<GamificationProvider>().fetchProgress();

      KidDoSuccessDialog.show(
        context,
        title: 'PATTERN PRO!',
        message: awarded
            ? 'Incredible! Your memory is razor sharp.'
            : 'Sequence cleared! You have already claimed a reward recently.',
        points: pointsAwarded,
        level: level,
        primaryActionLabel: 'AWESOME',
        onPrimaryAction: () => Navigator.pop(context),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to claim reward: $e')));
      }
    } finally {
      if (mounted) setState(() => _claiming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const colors = [
      KidTokens.coral,
      KidTokens.sky,
      KidTokens.marigold,
      KidTokens.leaf,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Pattern Tap')),
      body: KidDoBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(KidTokens.space4),
            child: Column(
              children: [
                KidDoGlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GAME STATUS',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: KidTokens.inkMuted,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: KidTokens.trackingWide,
                                ),
                          ),
                          Text(
                            _complete ? 'Cleared' : 'Round $_round',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: KidTokens.midnight,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                      if (_showing)
                        const QuestBadge(
                          label: 'Watching…',
                          icon: Icons.visibility_rounded,
                          color: KidTokens.marigold700,
                          background: KidTokens.surfaceMarigold,
                        )
                      else
                        const QuestBadge(
                          label: 'Your turn',
                          icon: Icons.touch_app_rounded,
                          color: KidTokens.leaf700,
                          background: KidTokens.surfaceLeaf,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: KidTokens.space5),
                Expanded(
                  child: GridView.builder(
                    itemCount: 4,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: KidTokens.space4,
                          mainAxisSpacing: KidTokens.space4,
                        ),
                    itemBuilder: (context, index) {
                      final active = _highlighted == index;
                      return GestureDetector(
                        onTapDown: (_) => _tapPad(index),
                        child: AnimatedContainer(
                          duration: KidTokens.durationFast,
                          decoration: BoxDecoration(
                            color: active
                                ? colors[index]
                                : colors[index].withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              KidTokens.radiusXl,
                            ),
                            border: Border.all(
                              color: active
                                  ? KidTokens.white
                                  : colors[index].withValues(alpha: 0.4),
                              width: 3,
                            ),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: colors[index].withValues(
                                        alpha: 0.45,
                                      ),
                                      blurRadius: 18,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : const [],
                          ),
                          child: Center(
                            child: Icon(
                              active
                                  ? Icons.star_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 40,
                              color: active
                                  ? KidTokens.white
                                  : KidTokens.inkMuted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
