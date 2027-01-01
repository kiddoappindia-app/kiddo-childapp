import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/core/utils/photo_proof_capture.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/child/domain/child_home_plan.dart';
import 'package:kiddo_child/features/school/presentation/controllers/school_provider.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class SchoolTabScreen extends StatefulWidget {
  const SchoolTabScreen({super.key});

  @override
  State<SchoolTabScreen> createState() => _SchoolTabScreenState();
}

class _SchoolTabScreenState extends State<SchoolTabScreen> {
  Map<String, dynamic>? _teacherInfo;
  final Set<String> _completingTaskIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAll());
  }

  Future<void> _loadAll() async {
    final auth = context.read<AuthProvider>();
    if (!isSchoolLinked(auth.user)) {
      // Children without a linked school never fetch class data.
      context.read<SchoolProvider>().clearTeacherInfo();
      if (mounted) setState(() => _teacherInfo = null);
      return;
    }
    await context.read<SchoolProvider>().loadSchoolData(
      classId: auth.user?.classId,
    );
    if (!mounted) return;
    final user = auth.user;
    if (user?.teacherId == null || user?.classId == null) {
      // Children without a class teacher skip the optional lookup instead of
      // firing a 404 on every visit to the School tab.
      context.read<SchoolProvider>().clearTeacherInfo();
      if (mounted) setState(() => _teacherInfo = null);
      return;
    }
    final provider = context.read<SchoolProvider>();
    await provider.fetchTeacherInfo();
    if (mounted) setState(() => _teacherInfo = provider.teacherInfo);
  }

  Future<void> _completeTask(Task task) async {
    if (!_completingTaskIds.add(task.id)) return;
    setState(() {});

    try {
      String? proofUrl;
      if (task.requiresPhoto) {
        try {
          proofUrl = await PhotoProofCapture.capture(context);
        } on PhotoProofException catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.message)));
          }
          return;
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Could not attach a photo: $error')),
            );
          }
          return;
        }
        if (proofUrl == null || proofUrl.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'A proof photo is required. The task was not submitted.',
                ),
              ),
            );
          }
          return;
        }
      }

      if (!mounted) return;
      await context.read<SchoolProvider>().completeTask(
        task.id,
        proofUrl: proofUrl,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task submitted! Waiting for approval.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not submit task: $error')),
        );
      }
    } finally {
      _completingTaskIds.remove(task.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SchoolProvider>();
    final auth = context.watch<AuthProvider>();

    if (!isSchoolLinked(auth.user)) {
      return Scaffold(
        backgroundColor: KidTokens.background,
        appBar: AppBar(title: const Text('School')),
        body: ListView(
          padding: const EdgeInsets.all(KidTokens.space4),
          children: const [
            SizedBox(height: KidTokens.space5),
            QuestEmptyState(
              icon: Icons.school_rounded,
              title: 'School is not linked yet',
              message:
                  'Ask a grown-up to connect your school and class. Until then, School stays hidden.',
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('School')),
      body: provider.loading
          ? const QuestLoading(message: 'Opening the school trail…')
          : RefreshIndicator(
              onRefresh: _loadAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(KidTokens.space4),
                children: [
                  const QuestPageHeader(
                    eyebrow: 'Class trail',
                    title: 'School',
                    subtitle: 'Class quests and achievements in one place.',
                  ),
                  const SizedBox(height: KidTokens.space4),
                  if (_teacherInfo != null) ...[
                    _buildTeacherHeader(),
                    const SizedBox(height: KidTokens.space3),
                  ],
                  _buildHeader(auth),
                  const SizedBox(height: KidTokens.space3),
                  _buildStatsRow(provider),
                  const SizedBox(height: KidTokens.space3),
                  _buildDueSoonBanner(provider),
                  const SizedBox(height: KidTokens.space1),
                  _buildTasksSection(provider),
                  const SizedBox(height: KidTokens.space5),
                  _buildBadgesSection(),
                  const SizedBox(height: KidTokens.space5),
                  _buildLeaderboardSection(provider),
                  const SizedBox(height: KidTokens.space6),
                ],
              ),
            ),
    );
  }

  Widget _buildTeacherHeader() {
    final teacher = _teacherInfo!;
    return QuestSurface(
      color: KidTokens.surfaceSky,
      borderColor: KidTokens.sky.withValues(alpha: 0.3),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: KidTokens.sky,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_rounded, color: KidTokens.midnight),
          ),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher['teacherName']?.toString() ?? 'Your teacher',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${teacher['schoolName'] ?? ''} · ${teacher['className'] ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          QuestBadge(
            label: teacher['classCode']?.toString() ?? 'Class',
            icon: Icons.tag_rounded,
            color: KidTokens.sky700,
            background: KidTokens.card,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AuthProvider auth) {
    final schoolName = auth.user?.school;
    return QuestSurface(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: KidTokens.surfaceMarigold,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: KidTokens.marigold700,
              size: 25,
            ),
          ),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schoolName != null && schoolName.isNotEmpty
                      ? schoolName
                      : 'School hub',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'School tasks and achievements',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(SchoolProvider provider) {
    final total = provider.schoolTasks.length;
    final completed = provider.schoolTasks.where((task) => task.isDone).length;
    final earned = provider.schoolTasks
        .where((task) => task.isDone)
        .fold<int>(0, (sum, task) => sum + task.points);
    final pending = total - completed;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - KidTokens.space2) / 2;
        return Wrap(
          spacing: KidTokens.space2,
          runSpacing: KidTokens.space2,
          children: [
            SizedBox(
              width: width,
              child: QuestStatTile(
                icon: Icons.assignment_rounded,
                value: '$total',
                label: 'Tasks',
                color: KidTokens.sky700,
                background: KidTokens.surfaceSky,
              ),
            ),
            SizedBox(
              width: width,
              child: QuestStatTile(
                icon: Icons.check_circle_rounded,
                value: '$completed',
                label: 'Done',
                color: KidTokens.leaf700,
                background: KidTokens.surfaceLeaf,
              ),
            ),
            SizedBox(
              width: width,
              child: QuestStatTile(
                icon: Icons.stars_rounded,
                value: '$earned',
                label: 'Points',
                color: KidTokens.marigold700,
                background: KidTokens.surfaceMarigold,
              ),
            ),
            SizedBox(
              width: width,
              child: QuestStatTile(
                icon: Icons.pending_actions_rounded,
                value: '$pending',
                label: 'Pending',
                color: KidTokens.coral700,
                background: KidTokens.surfaceCoral,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDueSoonBanner(SchoolProvider provider) {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    final dueSoon = provider.schoolTasks.where((task) {
      if (task.status == 'completed' || task.status == 'approved') return false;
      if (task.dueDate == null) return false;
      return task.dueDate!.isBefore(tomorrow) &&
          task.dueDate!.isAfter(now.subtract(const Duration(hours: 1)));
    }).toList();

    if (dueSoon.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: KidTokens.space3),
      child: QuestSurface(
        color: KidTokens.surfaceMarigold,
        borderColor: KidTokens.marigold.withValues(alpha: 0.4),
        padding: const EdgeInsets.all(KidTokens.space3),
        child: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: KidTokens.marigold700,
              size: 22,
            ),
            const SizedBox(width: KidTokens.space2),
            Expanded(
              child: Text(
                '${dueSoon.length} school task${dueSoon.length == 1 ? '' : 's'} '
                'due ${dueSoon.any((task) => task.dueDate!.isBefore(now)) ? 'now' : 'tomorrow'}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: KidTokens.marigold700,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksSection(SchoolProvider provider) {
    final tasks = provider.schoolTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuestSectionTitle(
          title: 'School quests',
          subtitle: 'Class work from your teacher.',
        ),
        const SizedBox(height: KidTokens.space2),
        if (tasks.isEmpty && provider.error != null)
          QuestErrorState(
            title: 'Could not load school tasks',
            message: 'Check your connection, then try again.',
            onRetry: _loadAll,
          )
        else if (tasks.isEmpty)
          const QuestEmptyState(
            icon: Icons.school_rounded,
            title: 'No school tasks yet',
            message: 'Your teacher will add class quests here.',
          )
        else ...[
          if (provider.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: KidTokens.space2),
              child: Text(
                'Some school data could not be refreshed.',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: KidTokens.coral700),
              ),
            ),
          ...tasks.map((task) => _buildTaskCard(task)),
        ],
      ],
    );
  }

  Widget _buildTaskCard(Task task) {
    final isDone = task.isDone;
    final isReview = task.isReview;
    final isSubmitting = _completingTaskIds.contains(task.id);
    final color = isDone
        ? KidTokens.leaf700
        : isReview
        ? KidTokens.marigold700
        : KidTokens.sky700;
    final surface = isDone
        ? KidTokens.surfaceLeaf
        : isReview
        ? KidTokens.surfaceMarigold
        : KidTokens.surfaceSky;

    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Icon(
                  isDone
                      ? Icons.check_circle_rounded
                      : Icons.assignment_rounded,
                  color: color,
                  size: 21,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      '${task.points} pts · ${task.category}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: KidTokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              QuestBadge(
                label: isDone
                    ? 'Done'
                    : isReview
                    ? 'In review'
                    : 'School',
                icon: isDone
                    ? Icons.check_rounded
                    : isReview
                    ? Icons.hourglass_top_rounded
                    : Icons.school_rounded,
                color: color,
                background: surface,
              ),
            ],
          ),
          if (!isDone && !isReview) ...[
            const SizedBox(height: KidTokens.space3),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isSubmitting ? null : () => _completeTask(task),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
                child: Text(
                  isSubmitting
                      ? 'Submitting…'
                      : task.requiresPhoto
                      ? 'Add proof photo'
                      : 'Complete task',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadgesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuestSectionTitle(
          title: 'School achievements',
          subtitle: 'Class marks to aim for.',
        ),
        const SizedBox(height: KidTokens.space2),
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _badgeChip(
                Icons.star_rounded,
                'Star student',
                'Complete 10 tasks',
                KidTokens.marigold700,
                KidTokens.surfaceMarigold,
              ),
              const SizedBox(width: KidTokens.space2),
              _badgeChip(
                Icons.menu_book_rounded,
                'Bookworm',
                'Finish 5 reading tasks',
                KidTokens.sky700,
                KidTokens.surfaceSky,
              ),
              const SizedBox(width: KidTokens.space2),
              _badgeChip(
                Icons.local_fire_department_rounded,
                'Streak master',
                '7-day streak',
                KidTokens.coral700,
                KidTokens.surfaceCoral,
              ),
              const SizedBox(width: KidTokens.space2),
              _badgeChip(
                Icons.verified_rounded,
                'Perfect score',
                'All tasks on time',
                KidTokens.leaf700,
                KidTokens.surfaceLeaf,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badgeChip(
    IconData icon,
    String title,
    String description,
    Color color,
    Color surface,
  ) {
    return SizedBox(
      width: 128,
      child: QuestSurface(
        padding: const EdgeInsets.all(KidTokens.space2),
        color: surface,
        borderColor: color.withValues(alpha: 0.35),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: KidTokens.space1),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              description,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardSection(SchoolProvider provider) {
    if (provider.leaderboard.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const QuestSectionTitle(
          title: 'Class rank',
          subtitle: 'Top five in your class.',
        ),
        const SizedBox(height: KidTokens.space2),
        ...provider.leaderboard.take(5).map((entry) {
          return QuestSurface(
            margin: const EdgeInsets.only(bottom: KidTokens.space2),
            padding: const EdgeInsets.all(KidTokens.space3),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: entry.rank <= 3
                        ? KidTokens.surfaceMarigold
                        : KidTokens.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: entry.rank <= 3
                          ? KidTokens.marigold
                          : KidTokens.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${entry.rank}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: entry.rank <= 3
                            ? KidTokens.marigold700
                            : KidTokens.inkMuted,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: KidTokens.space3),
                Expanded(
                  child: Text(
                    '${entry.firstName} ${entry.lastName ?? ''}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: KidTokens.midnight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${entry.points} pts',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: KidTokens.marigold700,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
