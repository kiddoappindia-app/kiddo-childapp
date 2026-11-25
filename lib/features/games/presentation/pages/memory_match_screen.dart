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

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  final List<String> _base = ['A', 'B', 'C', 'D', 'A', 'B', 'C', 'D'];
  late List<String> _cards;
  List<int> _revealed = [];
  List<int> _matched = [];
  int _moves = 0;
  bool _busy = false;
  bool _claiming = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _cards = List<String>.from(_base)..shuffle(Random());
    _revealed = [];
    _matched = [];
    _moves = 0;
    _busy = false;
    setState(() {});
  }

  Future<void> _tap(int index) async {
    if (_busy || _matched.contains(index) || _revealed.contains(index)) return;
    setState(() => _revealed.add(index));

    if (_revealed.length == 2) {
      _moves += 1;
      final first = _revealed[0];
      final second = _revealed[1];
      if (_cards[first] == _cards[second]) {
        setState(() {
          _matched.addAll(_revealed);
          _revealed = [];
        });
        if (_matched.length == _cards.length) {
          await _claimReward();
        }
      } else {
        _busy = true;
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) {
          setState(() {
            _revealed = [];
            _busy = false;
          });
        }
      }
    }
  }

  Future<void> _claimReward() async {
    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();
    if (_claiming) return;
    setState(() => _claiming = true);
    try {
      final response = await wallet.claimGameReward('/games/memory/reward', {
        'score': _matched.length ~/ 2,
        'moves': _moves,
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
        title: 'MEMORY MASTER!',
        message: awarded
            ? 'Great job! You found all the matches.'
            : 'Board cleared! You have already claimed a reward recently.',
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
    final cleared = _matched.length == _cards.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Match'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'New board',
            onPressed: _reset,
          ),
        ],
      ),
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
                            'PROGRESS',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: KidTokens.inkMuted,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: KidTokens.trackingWide,
                                ),
                          ),
                          Text(
                            cleared ? 'Completed' : 'Moves: $_moves',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: KidTokens.midnight,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                      QuestBadge(
                        label:
                            '${_matched.length ~/ 2} / ${_cards.length ~/ 2} pairs',
                        icon: Icons.grid_view_rounded,
                        color: KidTokens.leaf700,
                        background: KidTokens.surfaceLeaf,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KidTokens.space4),
                Expanded(
                  child: GridView.builder(
                    itemCount: _cards.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: KidTokens.space3,
                          crossAxisSpacing: KidTokens.space3,
                        ),
                    itemBuilder: (context, index) {
                      final visible =
                          _revealed.contains(index) || _matched.contains(index);
                      return GestureDetector(
                        onTap: () => _tap(index),
                        child: KidDoGlassCard(
                          padding: EdgeInsets.zero,
                          color: visible
                              ? KidTokens.surfaceSky
                              : KidTokens.card,
                          child: Center(
                            child: visible
                                ? Text(
                                    _cards[index],
                                    style: const TextStyle(
                                      fontFamily: KidTokens.fontDisplay,
                                      fontSize: 48,
                                      fontWeight: FontWeight.w800,
                                      color: KidTokens.midnight,
                                    ),
                                  )
                                : const Icon(
                                    Icons.question_mark_rounded,
                                    size: 40,
                                    color: KidTokens.inkMuted,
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
