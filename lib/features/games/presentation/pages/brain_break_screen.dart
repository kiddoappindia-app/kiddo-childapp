import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class BrainBreakScreen extends StatefulWidget {
  const BrainBreakScreen({super.key});

  @override
  State<BrainBreakScreen> createState() => _BrainBreakScreenState();
}

class _BrainBreakScreenState extends State<BrainBreakScreen> {
  String _tip = 'Taking a moment for yourself…';
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _fetchTip();
  }

  Future<void> _fetchTip() async {
    try {
      final response = await context
          .read<WalletProvider>()
          .fetchBrainBreakTip();
      if (mounted) {
        setState(() {
          _tip = response['tip'];
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _tip = 'Take a deep breath and relax your shoulders.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _completeBreak() async {
    setState(() => _saving = true);
    try {
      await context.read<WalletProvider>().completeBrainBreak();
      if (mounted) _showSuccess();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving progress: $error')),
        );
        setState(() => _saving = false);
      }
    }
  }

  void _showSuccess() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Brain refreshed!'),
        content: const Text(
          'You earned points for taking care of your mind. Great job!',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Great'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Brain Break')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(KidTokens.space6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                  color: KidTokens.surfaceSky,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.self_improvement_rounded,
                  size: 64,
                  color: KidTokens.sky700,
                ),
              ),
              const SizedBox(height: KidTokens.space6),
              if (_loading)
                const CircularProgressIndicator()
              else
                Text(
                  _tip,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w700,
                    height: KidTokens.lineHeightSnug,
                  ),
                ),
              const SizedBox(height: KidTokens.space12),
              if (!_loading)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _completeBreak,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      backgroundColor: KidTokens.sky,
                      foregroundColor: KidTokens.midnight,
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('I feel refreshed'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
