import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_shared/services/logger.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  static const int _defaultMinutes = 25;
  static const Duration _rewardCooldown = Duration(hours: 1);
  static DateTime? _lastRewardAt;

  int _remainingSeconds = _defaultMinutes * 60;
  Timer? _timer;
  bool _claiming = false;
  bool _completed = false;

  bool get _cooldownActive =>
      _lastRewardAt != null &&
      DateTime.now().difference(_lastRewardAt!) < _rewardCooldown;

  void _startTimer() {
    if (_claiming || _completed) return;
    if (_cooldownActive) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You already earned focus points recently. Try again later.',
          ),
        ),
      );
      return;
    }
    if (_timer != null && _timer!.isActive) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _completeSession();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _resetTimer() {
    if (_completed || _claiming) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'This session is already complete. Come back later for more points.',
          ),
        ),
      );
      return;
    }
    _timer?.cancel();
    setState(() => _remainingSeconds = _defaultMinutes * 60);
  }

  String get _timeDisplay {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _completeSession() async {
    if (_claiming || _completed) return;
    if (_cooldownActive) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'You already earned focus points recently. Try again later.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _claiming = true);
    try {
      final result = await context.read<WalletProvider>().completeFocusSession({
        'durationSeconds': _defaultMinutes * 60,
      });
      if (!mounted) return;

      final awarded = result is Map
          ? (result['pointsAwarded'] as num?)?.toInt() ?? 0
          : 0;
      setState(() {
        _claiming = false;
        _completed = true;
      });
      _lastRewardAt = DateTime.now();
      _showDoneDialog(awarded);
    } catch (error) {
      Logger.error('Error completing focus session: $error');
      if (mounted) {
        setState(() => _claiming = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving progress: $error')),
        );
      }
    }
  }

  void _showDoneDialog(int awarded) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Well done!'),
        content: Text(
          awarded > 0
              ? 'You completed the focus session and earned $awarded points!'
              : 'You completed the focus session. Points were not awarded this time.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Focus Timer')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(KidTokens.space6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  color: KidTokens.surfaceSky,
                  shape: BoxShape.circle,
                  border: Border.all(color: KidTokens.sky, width: 3),
                ),
                child: Center(
                  child: Text(
                    _timeDisplay,
                    style: TextStyle(
                      fontFamily: KidTokens.fontMono,
                      fontSize: KidTokens.fontSize4xl,
                      fontWeight: FontWeight.w700,
                      color: KidTokens.midnight,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: KidTokens.space4),
              Text(
                'A calm 25-minute focus session.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: KidTokens.inkMuted),
              ),
              const SizedBox(height: KidTokens.space6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _claiming || _completed ? null : _startTimer,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(120, 48),
                    ),
                  ),
                  const SizedBox(width: KidTokens.space3),
                  OutlinedButton.icon(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reset'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(120, 48),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
