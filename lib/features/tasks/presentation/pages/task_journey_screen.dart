import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/utils/photo_proof_capture.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/avatar_moment.dart';
import 'package:kiddo_shared/models/task_v2.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_badge.dart';
import 'package:kiddo_shared/widgets/shadcn_loading.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import '../controllers/child_task_provider.dart';

class TaskJourneyScreen extends StatefulWidget {
  const TaskJourneyScreen({super.key});

  @override
  State<TaskJourneyScreen> createState() => _TaskJourneyScreenState();
}

class _TaskJourneyScreenState extends State<TaskJourneyScreen> {
  final Set<String> _workingTaskIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final childId = context.read<AuthProvider>().user?.id;
      if (childId != null) {
        context.read<ChildTaskProvider>().loadTasks(childId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ChildTaskProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const ShadcnLoading(message: 'Loading your quests...');
          }
          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(provider)),
              SliverToBoxAdapter(child: _buildQuestProgress(provider)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.pending_actions,
                        color: KidTokens.marigold700,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Active Quests (${provider.pendingTasks.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (provider.pendingTasks.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.celebration,
                            size: 64,
                            color: KidTokens.inkMuted,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'All quests completed!',
                            style: TextStyle(fontSize: 18),
                          ),
                          Text(
                            'Great job today!',
                            style: TextStyle(color: KidTokens.inkMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _buildQuestCard(provider.pendingTasks[i]),
                    childCount: provider.pendingTasks.length,
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: KidTokens.leaf700),
                      const SizedBox(width: 8),
                      Text(
                        'Submitted / Done (${provider.completedTasks.length})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _buildCompletedCard(provider.completedTasks[i]),
                  childCount: provider.completedTasks.length.clamp(0, 10),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(ChildTaskProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            KidTokens.midnight,
            KidTokens.midnight.withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quest Board',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: KidTokens.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${provider.counts.active} quests waiting for you!',
            style: TextStyle(
              color: KidTokens.white.withValues(alpha: 0.7),
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _headerStat(
                Icons.star_rounded,
                '${provider.totalPointsToday}',
                'Today',
              ),
              const SizedBox(width: 24),
              _headerStat(
                Icons.check_circle_rounded,
                '${provider.counts.done}',
                'Done',
              ),
              const SizedBox(width: 24),
              _headerStat(
                Icons.flag_rounded,
                '${provider.counts.active}',
                'Active',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(IconData icon, String value, String label) {
    return Row(
      children: [
        Icon(icon, size: 20, color: KidTokens.white),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: KidTokens.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: KidTokens.white.withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestProgress(ChildTaskProvider provider) {
    // Counters come from /tasks/v2/stats so they cover every task, not just
    // the first backend page.
    final total = provider.counts.total;
    // Only approved (rewarded) quests count as done. Submitted quests are
    // shown separately as "waiting for approval".
    final completed = provider.counts.done;
    final progress = total > 0 ? completed / total : 0.0;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ShadcnCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daily Progress',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: KidTokens.midnight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: KidTokens.cloud200,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestCard(TaskV2 task) {
    final completing =
        _workingTaskIds.contains(task.id) ||
        context.watch<ChildTaskProvider>().isCompleting(task.id);
    final difficultyColor =
        {
          'easy': KidTokens.leaf700,
          'medium': KidTokens.marigold700,
          'hard': KidTokens.coral700,
          'expert': KidTokens.sky700,
        }[task.difficulty] ??
        KidTokens.inkMuted;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ShadcnCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: difficultyColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(
                        _difficultyIcon(task.difficulty),
                        color: difficultyColor,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          task.category,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '${task.points}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: KidTokens.midnight,
                          fontSize: 20,
                        ),
                      ),
                      const Text('pts', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
              if (task.description.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    task.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ShadcnBadge(
                    text: task.difficultyLabel,
                    variant: task.difficulty == 'easy'
                        ? ShadcnBadgeVariant.success
                        : task.difficulty == 'hard'
                        ? ShadcnBadgeVariant.outline
                        : ShadcnBadgeVariant.secondary,
                  ),
                  if (task.estimatedMinutes > 0) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.timer, size: 14, color: KidTokens.inkMuted),
                    Text(
                      ' ${task.estimatedMinutes}min',
                      style: TextStyle(color: KidTokens.inkMuted, fontSize: 12),
                    ),
                  ],
                  if (task.needsApproval)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: ShadcnBadge(
                        text: 'Needs Approval',
                        variant: ShadcnBadgeVariant.warning,
                      ),
                    ),
                  if (task.requiresPhoto)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: ShadcnBadge(
                        text: 'Photo proof',
                        variant: ShadcnBadgeVariant.outline,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: completing ? null : () => _completeQuest(task),
                  icon: const Icon(Icons.check),
                  label: Text(completing ? 'Submitting...' : 'Complete Quest'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KidTokens.midnight,
                    foregroundColor: KidTokens.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedCard(TaskV2 task) {
    final waiting = task.isReview;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ShadcnCard(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                waiting ? Icons.hourglass_top_rounded : Icons.check_circle,
                color: waiting ? KidTokens.marigold700 : KidTokens.leaf700,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(
                      waiting ? 'Awaiting approval' : task.category,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (!waiting)
                Text(
                  '+${task.points}',
                  style: const TextStyle(
                    color: KidTokens.leaf700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _difficultyIcon(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return Icons.sentiment_satisfied_rounded;
      case 'medium':
        return Icons.local_fire_department_rounded;
      case 'hard':
        return Icons.priority_high_rounded;
      case 'expert':
        return Icons.auto_awesome_rounded;
      default:
        return Icons.flag_rounded;
    }
  }

  Future<void> _completeQuest(TaskV2 task) async {
    if (!_workingTaskIds.add(task.id)) return;
    setState(() {});

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Complete "${task.title}"?'),
          content: Text(
            task.needsApproval
                ? 'Submit "${task.title}" for a parent/teacher to approve?'
                : 'You will earn ${task.points} points!',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not yet'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Done!'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      String? proofUrl;
      if (task.requiresPhoto) {
        try {
          proofUrl = await PhotoProofCapture.capture(context);
        } on PhotoProofException catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(e.message)));
          }
          return;
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not attach a photo: $e')),
            );
          }
          return;
        }
        if (proofUrl == null || proofUrl.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'A proof photo is required. Your quest was not submitted.',
                ),
              ),
            );
          }
          return;
        }
      }

      if (!mounted) return;

      await context.read<ChildTaskProvider>().completeTask(
        task.id,
        proofUrl: proofUrl,
      );
      if (mounted) {
        await showAvatarMoment(
          context,
          kind: AvatarMomentKind.win,
          title: 'Quest complete!',
          message: task.needsApproval
              ? 'Sent to your family for approval.'
              : 'Points added to your adventure.',
          points: task.needsApproval ? 0 : task.points,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: KidTokens.coral700,
          ),
        );
      }
    } finally {
      _workingTaskIds.remove(task.id);
      if (mounted) setState(() {});
    }
  }
}
