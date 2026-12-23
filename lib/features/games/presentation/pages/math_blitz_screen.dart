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

class MathBlitzScreen extends StatefulWidget {
  const MathBlitzScreen({super.key});

  @override
  State<MathBlitzScreen> createState() => _MathBlitzScreenState();
}

class _MathBlitzScreenState extends State<MathBlitzScreen> {
  static const int _questionCount = 5;

  final Random _random = Random();
  final TextEditingController _answerController = TextEditingController();

  int _questionIndex = 0;
  int _score = 0;
  int _left = 0;
  int _right = 0;
  String _operator = '+';
  bool _claiming = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _nextQuestion();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _nextQuestion() {
    final standard = context.read<AuthProvider>().user?.standard ?? 1;
    final profile = _profileForStandard(standard);
    _operator = profile.operators[_random.nextInt(profile.operators.length)];

    switch (_operator) {
      case '+':
        _left = _randomInRange(profile.additionMin, profile.additionMax);
        _right = _randomInRange(profile.additionMin, profile.additionMax);
        break;
      case '-':
        _left = _randomInRange(profile.subtractionMin, profile.subtractionMax);
        _right = _randomInRange(profile.subtractionMin, profile.subtractionMax);
        if (_right > _left) {
          final temp = _left;
          _left = _right;
          _right = temp;
        }
        break;
      case 'x':
        _left = _randomInRange(2, profile.multiplicationMax);
        _right = _randomInRange(2, profile.multiplicationMax);
        break;
      default:
        _right = _randomInRange(2, profile.divisionMaxDivisor);
        final answer = _randomInRange(2, profile.divisionMaxAnswer);
        _left = _right * answer;
        break;
    }

    _answerController.clear();
    setState(() {});
  }

  int _randomInRange(int min, int max) {
    if (max <= min) return min;
    return min + _random.nextInt(max - min + 1);
  }

  int get _correctAnswer {
    switch (_operator) {
      case '+':
        return _left + _right;
      case '-':
        return _left - _right;
      case 'x':
        return _left * _right;
      default:
        return _left ~/ _right;
    }
  }

  Future<void> _submit() async {
    if (_finished || _claiming) return;

    final answer = int.tryParse(_answerController.text.trim());
    if (answer == _correctAnswer) {
      _score += 1;
    }

    if (_questionIndex == _questionCount - 1) {
      // Lock the round before claiming so a second tap on the last question
      // cannot submit (and claim) again.
      setState(() => _finished = true);
      await _claimReward();
      return;
    }

    setState(() => _questionIndex += 1);
    _nextQuestion();
  }

  Future<void> _claimReward() async {
    final auth = context.read<AuthProvider>();
    final wallet = context.read<WalletProvider>();
    if (_claiming) return;
    setState(() => _claiming = true);
    try {
      final response = await wallet.claimGameReward('/games/math/reward', {
        'score': _score,
        'moves': _questionCount,
      });
      if (!mounted) return;
      await auth.refreshProfile();
      if (!mounted) return;

      final response_ = response ?? <String, dynamic>{};
      final pointsAwarded = response_['pointsAwarded'] ?? 0;
      final awarded = response_['awarded'] == true;
      final levelRaw = response_['level'];
      final level = levelRaw is num ? levelRaw.toInt() : null;
      final isLoss = _score < 3;
      var cooldownHint = 'Come back later for more rewards!';
      final cooldownRaw = response_['cooldownEndsAt'];
      if (cooldownRaw is String && cooldownRaw.isNotEmpty) {
        final endsAt = DateTime.tryParse(cooldownRaw)?.toLocal();
        if (endsAt != null) {
          final hh = endsAt.hour.toString().padLeft(2, '0');
          final mm = endsAt.minute.toString().padLeft(2, '0');
          cooldownHint = 'Next reward unlocks at $hh:$mm.';
        }
      }

      // Refresh the dashboard card so new points/XP/level show on the way back.
      context.read<GamificationProvider>().fetchProgress();

      KidDoSuccessDialog.show(
        context,
        title: isLoss ? 'KEEP GOING!' : 'MATH WHIZ!',
        message: isLoss
            ? 'You got $_score/$_questionCount correct. Keep practicing to earn more points!'
            : (awarded
                  ? 'Excellent work! You scored $_score/$_questionCount.'
                  : 'Great job! You scored $_score/$_questionCount. $cooldownHint'),
        points: pointsAwarded,
        level: level,
        isLoss: isLoss,
        primaryActionLabel: 'DONE',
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
    final standard = context.watch<AuthProvider>().user?.standard ?? 1;
    final profile = _profileForStandard(standard);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Math Blitz'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Restart round',
            onPressed: () {
              setState(() {
                _questionIndex = 0;
                _score = 0;
                _finished = false;
                _claiming = false;
              });
              _nextQuestion();
            },
          ),
        ],
      ),
      body: KidDoBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(KidTokens.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KidDoGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'QUESTION ${_questionIndex + 1} OF $_questionCount',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: KidTokens.inkMuted,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: KidTokens.trackingWide,
                                ),
                          ),
                          QuestBadge(
                            label: 'Score $_score',
                            icon: Icons.star_rounded,
                            color: KidTokens.marigold700,
                            background: KidTokens.surfaceMarigold,
                          ),
                        ],
                      ),
                      const SizedBox(height: KidTokens.space1),
                      Text(
                        'Standard $standard · ${profile.label}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: KidTokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KidTokens.space5),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      KidDoGlassCard(
                        padding: const EdgeInsets.all(KidTokens.space6),
                        child: Text(
                          '$_left $_operator $_right',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displaySmall
                              ?.copyWith(
                                color: KidTokens.midnight,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      const SizedBox(height: KidTokens.space5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: KidTokens.space5,
                          vertical: KidTokens.space2,
                        ),
                        decoration: BoxDecoration(
                          color: KidTokens.card,
                          borderRadius: BorderRadius.circular(
                            KidTokens.radiusXl,
                          ),
                          border: Border.all(color: KidTokens.border),
                          boxShadow: KidTokens.shadowSm,
                        ),
                        child: TextField(
                          controller: _answerController,
                          keyboardType: TextInputType.number,
                          autofocus: true,
                          enabled: !_finished && !_claiming,
                          style: const TextStyle(
                            fontFamily: KidTokens.fontMono,
                            color: KidTokens.midnight,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            hintText: '?',
                            filled: false,
                            border: InputBorder.none,
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(height: KidTokens.space5),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _claiming || _finished ? null : _submit,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            backgroundColor: KidTokens.marigold,
                            foregroundColor: KidTokens.midnight,
                          ),
                          child: Text(
                            _claiming
                                ? 'Saving…'
                                : _finished
                                ? 'Round complete'
                                : 'Submit',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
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

class _MathDifficultyProfile {
  final String label;
  final List<String> operators;
  final int additionMin;
  final int additionMax;
  final int subtractionMin;
  final int subtractionMax;
  final int multiplicationMax;
  final int divisionMaxDivisor;
  final int divisionMaxAnswer;

  const _MathDifficultyProfile({
    required this.label,
    required this.operators,
    required this.additionMin,
    required this.additionMax,
    required this.subtractionMin,
    required this.subtractionMax,
    this.multiplicationMax = 5,
    this.divisionMaxDivisor = 2,
    this.divisionMaxAnswer = 5,
  });
}

_MathDifficultyProfile _profileForStandard(int standard) {
  if (standard <= 1) {
    return const _MathDifficultyProfile(
      label: 'Tiny numbers and easy adding',
      operators: ['+'],
      additionMin: 1,
      additionMax: 10,
      subtractionMin: 1,
      subtractionMax: 10,
    );
  }
  if (standard <= 2) {
    return const _MathDifficultyProfile(
      label: 'Addition and subtraction within 20',
      operators: ['+', '-'],
      additionMin: 1,
      additionMax: 20,
      subtractionMin: 1,
      subtractionMax: 20,
    );
  }
  if (standard <= 4) {
    return const _MathDifficultyProfile(
      label: 'Bigger sums and first multiplication',
      operators: ['+', '-', 'x'],
      additionMin: 5,
      additionMax: 50,
      subtractionMin: 5,
      subtractionMax: 50,
      multiplicationMax: 6,
    );
  }
  if (standard <= 6) {
    return const _MathDifficultyProfile(
      label: 'Multiplication and clean division',
      operators: ['+', '-', 'x', '/'],
      additionMin: 10,
      additionMax: 100,
      subtractionMin: 10,
      subtractionMax: 100,
      multiplicationMax: 10,
      divisionMaxDivisor: 10,
      divisionMaxAnswer: 10,
    );
  }
  return const _MathDifficultyProfile(
    label: 'Fast mixed operations',
    operators: ['+', '-', 'x', '/'],
    additionMin: 25,
    additionMax: 200,
    subtractionMin: 25,
    subtractionMax: 200,
    multiplicationMax: 12,
    divisionMaxDivisor: 12,
    divisionMaxAnswer: 12,
  );
}
