import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class KnowledgeQuestScreen extends StatefulWidget {
  const KnowledgeQuestScreen({super.key});

  @override
  State<KnowledgeQuestScreen> createState() => _KnowledgeQuestScreenState();
}

class _KnowledgeQuestScreenState extends State<KnowledgeQuestScreen> {
  Map<String, dynamic>? _question;
  bool _loading = true;
  String? _selectedOption;
  bool _submitting = false;
  Map<String, dynamic>? _result;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _fetchQuestion();
  }

  Future<void> _fetchQuestion() async {
    if (mounted) setState(() => _loading = true);
    try {
      final response = await context
          .read<WalletProvider>()
          .fetchKnowledgeQuest();
      if (mounted) {
        setState(() {
          _question = response;
          _loadError = response == null
              ? 'No question is available right now.'
              : null;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadError = 'Could not load the quest. Please try again.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _submitAnswer() async {
    if (_selectedOption == null || _question == null) return;
    setState(() => _submitting = true);
    try {
      final response = await context
          .read<WalletProvider>()
          .answerKnowledgeQuest({
            'questionId': _question!['id'],
            'answer': _selectedOption,
          });
      if (mounted) {
        setState(() {
          _result = response;
          _submitting = false;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting answer: $error')),
        );
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Knowledge Quest')),
      body: _loading
          ? const QuestLoading(message: 'Finding a question…')
          : _question == null
          ? Padding(
              padding: const EdgeInsets.all(KidTokens.space4),
              child: QuestErrorState(
                title: 'No question right now',
                message:
                    _loadError ??
                    'No question is available right now. Check back soon.',
                onRetry: _fetchQuestion,
              ),
            )
          : _result == null
          ? _buildQuestion()
          : _buildResult(),
    );
  }

  Widget _buildQuestion() {
    final options = (_question!['options'] as List).cast<dynamic>();
    return ListView(
      padding: const EdgeInsets.all(KidTokens.space4),
      children: [
        const QuestPageHeader(
          eyebrow: 'Brain trail',
          title: 'Knowledge Quest',
          subtitle: 'One question, one step further.',
        ),
        const SizedBox(height: KidTokens.space4),
        QuestSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: KidTokens.surfaceMarigold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: KidTokens.marigold700,
                ),
              ),
              const SizedBox(height: KidTokens.space3),
              Text(
                _question!['question']?.toString() ?? '',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                  height: KidTokens.lineHeightSnug,
                ),
              ),
              const SizedBox(height: KidTokens.space4),
              for (final option in options)
                Padding(
                  padding: const EdgeInsets.only(bottom: KidTokens.space2),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          setState(() => _selectedOption = option.toString()),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: _selectedOption == option.toString()
                            ? KidTokens.surfaceSky
                            : KidTokens.card,
                        side: BorderSide(
                          color: _selectedOption == option.toString()
                              ? KidTokens.sky
                              : KidTokens.border,
                          width: _selectedOption == option.toString() ? 2 : 1,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: KidTokens.space3,
                          horizontal: KidTokens.space4,
                        ),
                        alignment: Alignment.centerLeft,
                      ),
                      child: Text(
                        option.toString(),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: KidTokens.midnight,
                          fontWeight: _selectedOption == option.toString()
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: KidTokens.space3),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _selectedOption == null || _submitting
                      ? null
                      : _submitAnswer,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit answer'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    final correct = _result!['correct'] == true;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KidTokens.space5),
        child: QuestSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 80,
                color: correct ? KidTokens.leaf : KidTokens.coral,
              ),
              const SizedBox(height: KidTokens.space4),
              Text(
                correct ? 'Correct!' : 'Not quite…',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (!correct) ...[
                const SizedBox(height: KidTokens.space2),
                Text(
                  'The correct answer was: ${_result!['correctAnswer']}',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
              const SizedBox(height: KidTokens.space3),
              QuestBadge(
                label: '+${_result!['pointsAwarded']} points',
                icon: Icons.star_rounded,
                color: KidTokens.marigold700,
                background: KidTokens.surfaceMarigold,
              ),
              const SizedBox(height: KidTokens.space5),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to dashboard'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
