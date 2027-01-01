import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/core/audio/victory_sound.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/avatar_moment.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/core/utils/photo_proof_capture.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/child/domain/child_home_plan.dart';
import 'package:kiddo_child/features/child/presentation/widgets/child_stats_strip.dart';
import 'package:kiddo_child/features/child/presentation/widgets/kid_floating_nav.dart';
import 'package:kiddo_child/features/child/presentation/widgets/next_quest_hero.dart';
import 'package:kiddo_child/features/child/presentation/widgets/photo_proof_flow.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_card.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_friendly_copy.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_reward_card.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_task_style.dart';
import 'package:kiddo_child/features/gamification/domain/entities/player_progress.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/dialogs/kiddo_success_dialog.dart';
import 'package:kiddo_shared/models/reward.dart';
import 'package:kiddo_shared/models/task.dart';
import 'package:kiddo_shared/models/user.dart' as app_model;
import 'package:kiddo_shared/services/reward_service.dart';
import 'package:kiddo_shared/services/notification_inbox_service.dart';
import 'package:kiddo_shared/services/task_service.dart';
import 'package:kiddo_shared/theme/kid_design_tokens.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// The child's home screen.
///
/// Data flow is unchanged: tasks and rewards come from the existing services,
/// completion still routes through the proof-photo flow, and every destination
/// keeps its existing route.
class ChildDashboardScreen extends StatefulWidget {
  const ChildDashboardScreen({super.key});

  @override
  State<ChildDashboardScreen> createState() => _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends State<ChildDashboardScreen>
    with WidgetsBindingObserver {
  static const int _navIndexBoard = 0;
  static const int _todayLimit = 5;
  static const int _doneLanePreviewLimit = 10;

  List<Task> _tasks = [];
  List<Reward> _rewards = [];
  bool _loading = true;
  String? _error;
  int _navIndex = _navIndexBoard;
  bool _showMoreRoutines = false;
  bool _showCompleted = false;
  final Set<String> _submittingTaskIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    // Deferred: providers notify synchronously, which is illegal while this
    // widget is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initProviders();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(NotificationInboxService.instance.refreshUnreadCount());
    }
  }

  void _initProviders() {
    final gamification = context.read<GamificationProvider>();
    if (!gamification.initialized) {
      gamification.initialize();
    }
    final avatar = context.read<AvatarProvider>();
    if (!avatar.initialLoadDone && avatar.avatar == null) {
      unawaited(avatar.loadInitialData());
    }
  }

  Future<void> _loadData({bool silent = false}) async {
    if (!mounted) return;
    if (!silent) setState(() => _loading = true);
    try {
      final tasks = await TaskService.fetchTasks();
      final rewards = await RewardService.fetchRewards();
      if (!mounted) return;
      setState(() {
        _tasks = tasks;
        _rewards = rewards;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        unawaited(NotificationInboxService.instance.refreshUnreadCount());
      }
    }
  }

  /// Opens the photo-first sheet for photo quests, or asks for confirmation on
  /// simple quests. The submit spinner only appears after the child confirms.
  Future<void> _markDone(Task task) async {
    if (_submittingTaskIds.contains(task.id)) return;
    final settings =
        context.read<AuthProvider>().user?.settings ?? app_model.UserSettings();

    String? proofUrl;
    if (task.requiresPhoto) {
      try {
        proofUrl = await PhotoProofFlow.run(
          context,
          animationsEnabled: settings.animationsEnabled,
        );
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
            SnackBar(
              content: Text(QuestBoardCopy.photoCaptureFailed('$error')),
            ),
          );
        }
        return;
      }
      // Cancelled at the source picker or preview: no submission, no noise.
      if (proofUrl == null || proofUrl.isEmpty) return;
    } else {
      final theme = Theme.of(context);
      final friendlyTitle = QuestFriendlyCopy.forTask(task).title;
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(QuestBoardCopy.finishTitle),
          content: Text(
            QuestBoardCopy.finishBody(friendlyTitle),
            style: theme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text(QuestBoardCopy.notYet),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text(QuestBoardCopy.yesDone),
            ),
          ],
        ),
      );
      if (confirm != true || !mounted) return;
    }

    await _submitQuest(
      task,
      proofUrl: proofUrl,
      animationsEnabled: settings.animationsEnabled,
    );
  }

  Future<void> _submitQuest(
    Task task, {
    String? proofUrl,
    required bool animationsEnabled,
  }) async {
    if (_submittingTaskIds.contains(task.id)) return;
    setState(() => _submittingTaskIds.add(task.id));
    try {
      await TaskService.completeTask(task.id, proofUrl: proofUrl);
      await _loadData(silent: true);
      if (animationsEnabled) unawaited(VictorySound.play());
      if (mounted) {
        await showAvatarMoment(
          context,
          kind: AvatarMomentKind.win,
          title: QuestBoardCopy.questSubmittedTitle,
          message: QuestBoardCopy.questSubmittedBody,
          animated: animationsEnabled,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(QuestBoardCopy.completeFailed('$error'))),
        );
      }
    } finally {
      _submittingTaskIds.remove(task.id);
      if (mounted) setState(() {});
    }
  }

  Future<void> _redeemReward(Reward reward) async {
    final auth = context.read<AuthProvider>();
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(QuestBoardCopy.redeemTitle),
        content: Text(
          QuestBoardCopy.redeemBody(reward.title, reward.pointsCost),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(QuestBoardCopy.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(QuestBoardCopy.confirm),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await RewardService.redeemReward(reward.id);
      if (!mounted) return;
      await auth.refreshProfile();
      await _loadData(silent: true);
      if (mounted) {
        KidDoSuccessDialog.show(
          context,
          title: KidStrings.rewardUnlocked,
          message: '${reward.title} ${KidStrings.hooray}',
          points: reward.pointsCost,
          primaryActionLabel: KidStrings.hooray,
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(QuestBoardCopy.redeemFailed('$error'))),
        );
      }
    }
  }

  Future<void> _showProof(Task task) async {
    final url = task.proofUrl;
    if (url == null || url.isEmpty) return;

    Widget preview;
    if (url.startsWith('http://') || url.startsWith('https://')) {
      preview = Image.network(
        url,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Padding(
            padding: EdgeInsets.all(KidTokens.space8),
            child: Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) => const _ProofError(),
      );
    } else if (url.startsWith('data:')) {
      Uint8List? bytes;
      final comma = url.indexOf(',');
      if (comma > 0) {
        try {
          bytes = base64Decode(url.substring(comma + 1));
        } catch (_) {
          bytes = null;
        }
      }
      preview = bytes == null
          ? const _ProofError()
          : Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const _ProofError(),
            );
    } else {
      preview = const _ProofError();
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(QuestBoardCopy.proofPreviewTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 360),
          child: preview,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(QuestBoardCopy.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    // Session ended (logout, revoked token, 401): leave the dashboard for the
    // login screen instead of showing a stale logged-out shell.
    if (user == null && !auth.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil('/login', (route) => false);
      });
      return const Scaffold(
        backgroundColor: KidTokens.background,
        body: Center(child: CircularProgressIndicator(color: KidTokens.sky700)),
      );
    }

    final settings = user?.settings ?? app_model.UserSettings();
    if (_isLocked(settings)) return _buildLockedScreen(user);

    final gamification = context.watch<GamificationProvider>();
    final progress = gamification.progress;
    final streak =
        gamification.streakInfo?.currentStreak ??
        progress?.streak ??
        user?.streak ??
        0;
    final coins = user?.points ?? 0;

    final now = DateTime.now();
    final todayTasks =
        _tasks
            .where(
              (task) =>
                  !task.isArchived &&
                  QuestTaskStyle.taskAppearsOnDay(task, now),
            )
            .toList()
          ..sort(QuestTaskStyle.compareForBoard);

    // Today's focus list is the active lane for today. Dated tasks from
    // earlier days never linger here; review and done keep their history.
    final activeTasks = todayTasks.where((task) => task.isActive).toList()
      ..sort(QuestTaskStyle.compareForBoard);
    final reviewTasks =
        _tasks.where((task) => !task.isArchived && task.isReview).toList()
          ..sort(QuestTaskStyle.compareForBoard);
    final doneTasks =
        _tasks.where((task) => !task.isArchived && task.isDone).toList()
          ..sort(QuestTaskStyle.compareForDone);

    final plan = ChildHomePlan.fromActiveTasks(activeTasks, limit: _todayLimit);
    final showSchool = isSchoolLinked(user);

    final navItems = <KidFloatingNavItem>[
      const KidFloatingNavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: QuestBoardCopy.navBoard,
        route: AppRoutes.childDashboard,
      ),
      if (showSchool)
        const KidFloatingNavItem(
          icon: Icons.school_outlined,
          activeIcon: Icons.school_rounded,
          label: QuestBoardCopy.school,
          route: AppRoutes.school,
        ),
      const KidFloatingNavItem(
        icon: Icons.sports_esports_outlined,
        activeIcon: Icons.sports_esports_rounded,
        label: KidStrings.games,
        route: AppRoutes.games,
      ),
      const KidFloatingNavItem(
        icon: Icons.shopping_bag_outlined,
        activeIcon: Icons.shopping_bag_rounded,
        label: KidStrings.shop,
        route: AppRoutes.shop,
      ),
      const KidFloatingNavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: QuestBoardCopy.navMe,
        route: AppRoutes.settings,
      ),
    ];

    return Scaffold(
      backgroundColor: KidTokens.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _loadData(silent: true),
          color: KidTokens.sky700,
          backgroundColor: KidTokens.card,
          child: _buildBody(
            user: user,
            settings: settings,
            progress: progress,
            activeTasks: activeTasks,
            reviewTasks: reviewTasks,
            doneTasks: doneTasks,
            plan: plan,
            streak: streak,
            coins: coins,
          ),
        ),
      ),
      extendBody: true,
      bottomNavigationBar: KidFloatingNav(
        currentIndex: _navIndex < navItems.length ? _navIndex : 0,
        items: navItems,
        onTap: (index) {
          if (index == _navIndexBoard) {
            setState(() => _navIndex = _navIndexBoard);
            return;
          }
          setState(() => _navIndex = index);
          Navigator.pushNamed(context, navItems[index].route).then((_) {
            if (mounted) setState(() => _navIndex = _navIndexBoard);
          });
        },
      ),
    );
  }

  Widget _buildBody({
    required app_model.User? user,
    required app_model.UserSettings settings,
    required PlayerProgress? progress,
    required List<Task> activeTasks,
    required List<Task> reviewTasks,
    required List<Task> doneTasks,
    required ChildHomePlan plan,
    required int streak,
    required int coins,
  }) {
    if (_loading && _tasks.isEmpty && _rewards.isEmpty && _error == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 180),
        children: const [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: KidTokens.space4),
                Text(QuestBoardCopy.loading),
              ],
            ),
          ),
        ],
      );
    }

    if (_error != null && _tasks.isEmpty && _rewards.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          KidTokens.space4,
          140,
          KidTokens.space4,
          KidTokens.space8,
        ),
        children: [
          _EmptyStatePanel(
            icon: Icons.cloud_off_rounded,
            title: QuestBoardCopy.loadErrorTitle,
            body: QuestBoardCopy.loadErrorBody,
            actionLabel: QuestBoardCopy.tryAgain,
            onAction: () => _loadData(),
          ),
        ],
      );
    }

    final level = progress?.level ?? user?.level ?? 1;
    final xp = progress?.xp ?? user?.xp ?? 0;
    final nextLevelXP = progress?.nextLevelXP ?? 100;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  KidTokens.space4,
                  KidTokens.space4,
                  KidTokens.space4,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, user, settings),
                    const SizedBox(height: KidTokens.space3),
                    ChildStatsStrip(
                      level: level,
                      xp: xp,
                      nextLevelXP: nextLevelXP,
                      coins: coins,
                      streak: streak,
                    ),
                    const SizedBox(height: KidTokens.space4),
                    if (_error != null) ...[
                      _InlineErrorBanner(
                        message: QuestBoardCopy.loadErrorHint,
                        onRetry: () => _loadData(silent: true),
                      ),
                      const SizedBox(height: KidTokens.space3),
                    ],
                    _buildHero(plan, activeTasks),
                    // The hero already features the first quest, so today's
                    // list continues from the next one without repeating it.
                    if (plan.focus.length > 1) ...[
                      const SizedBox(height: KidTokens.space4),
                      const _SectionHeading(
                        title: QuestBoardCopy.homeTodayQuests,
                      ),
                      const SizedBox(height: KidTokens.space2),
                      ...plan.focus
                          .skip(1)
                          .map(
                            (task) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: KidTokens.space2,
                              ),
                              child: _buildQuestCard(task),
                            ),
                          ),
                    ],
                    if (plan.extra.isNotEmpty) ...[
                      const SizedBox(height: KidTokens.space2),
                      _RoutineToggle(
                        label: QuestBoardCopy.homeMoreRoutines,
                        trailing: QuestBoardCopy.homeMoreRoutinesCount(
                          plan.extra.length,
                        ),
                        expanded: _showMoreRoutines,
                        onTap: () => setState(
                          () => _showMoreRoutines = !_showMoreRoutines,
                        ),
                      ),
                      if (_showMoreRoutines)
                        Padding(
                          padding: const EdgeInsets.only(top: KidTokens.space2),
                          child: Column(
                            children: [
                              for (final task in plan.extra)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: KidTokens.space2,
                                  ),
                                  child: _buildQuestCard(task),
                                ),
                            ],
                          ),
                        ),
                    ],
                    if (reviewTasks.isNotEmpty) ...[
                      const SizedBox(height: KidTokens.space4),
                      const _SectionHeading(
                        title: QuestBoardCopy.homeWaitingTitle,
                      ),
                      const SizedBox(height: KidTokens.space2),
                      ...reviewTasks.map(
                        (task) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: KidTokens.space2,
                          ),
                          child: _buildQuestCard(task),
                        ),
                      ),
                    ],
                    if (doneTasks.isNotEmpty) ...[
                      const SizedBox(height: KidTokens.space2),
                      _RoutineToggle(
                        label: QuestBoardCopy.homeCompletedTitle,
                        trailing: '${doneTasks.length}',
                        expanded: _showCompleted,
                        onTap: () =>
                            setState(() => _showCompleted = !_showCompleted),
                      ),
                      if (_showCompleted)
                        Padding(
                          padding: const EdgeInsets.only(top: KidTokens.space3),
                          child: Column(
                            children: [
                              if (doneTasks.length > _doneLanePreviewLimit)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: KidTokens.space2,
                                  ),
                                  child: Text(
                                    QuestBoardCopy.showingLatest(
                                      _doneLanePreviewLimit,
                                      doneTasks.length,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: KidTokens.inkMuted),
                                  ),
                                ),
                              for (final task in doneTasks.take(
                                _doneLanePreviewLimit,
                              ))
                                Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: KidTokens.space3,
                                  ),
                                  child: _buildQuestCard(task),
                                ),
                            ],
                          ),
                        ),
                    ],
                    const SizedBox(height: KidTokens.space5),
                    _buildRewards(user),
                    // Keep the last card clear of the floating nav island.
                    const SizedBox(
                      height: KidTokens.space24 + KidTokens.space6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHero(ChildHomePlan plan, List<Task> activeTasks) {
    if (plan.focus.isNotEmpty) {
      final first = plan.focus.first;
      return NextQuestHero(
        task: first,
        completing: _submittingTaskIds.contains(first.id),
        onComplete: () => _markDone(first),
        onViewProof: first.proofUrl?.isNotEmpty == true
            ? () => _showProof(first)
            : null,
      );
    }

    final noQuestsAtAll = _tasks.isEmpty;
    return _EmptyStatePanel(
      icon: noQuestsAtAll ? Icons.explore_rounded : Icons.checklist_rounded,
      title: QuestBoardCopy.homeAllClearTitle,
      body: noQuestsAtAll
          ? QuestBoardCopy.addFirstQuestBody
          : QuestBoardCopy.homeAllClearBody,
      actionLabel: noQuestsAtAll
          ? QuestBoardCopy.refreshBoard
          : QuestBoardCopy.browseGames,
      onAction: noQuestsAtAll
          ? () => _loadData()
          : () => Navigator.pushNamed(context, AppRoutes.games),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    app_model.User? user,
    app_model.UserSettings settings,
  ) {
    final canCustomizeAvatar = user?.settings.avatarCustomization ?? true;
    final avatar = context.watch<AvatarProvider>();
    final look = PlushLook.resolve(avatar.baseConfig, avatar.previewEquipped);
    final initial = user?.firstName.isNotEmpty == true
        ? user!.firstName[0].toUpperCase()
        : '?';

    return Row(
      children: [
        Semantics(
          button: canCustomizeAvatar,
          label: canCustomizeAvatar ? QuestBoardCopy.customizeAvatar : null,
          child: GestureDetector(
            onTap: canCustomizeAvatar
                ? () => Navigator.pushNamed(context, AppRoutes.avatarStudio)
                : null,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: KidTokens.surfaceSky,
                    shape: BoxShape.circle,
                    border: Border.all(color: KidTokens.sky, width: 2),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          initial,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: KidTokens.midnight,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        PlushAvatarView(
                          look: look,
                          size: 54,
                          focus: PlushFocus.head,
                          animate: settings.animationsEnabled,
                        ),
                      ],
                    ),
                  ),
                ),
                if (canCustomizeAvatar)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: KidTokens.marigold,
                        shape: BoxShape.circle,
                        border: Border.all(color: KidTokens.card, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 11,
                        color: KidTokens.midnight,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: KidTokens.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                QuestBoardCopy.greeting(
                  user?.firstName.isNotEmpty == true
                      ? user!.firstName
                      : QuestBoardCopy.greetingFallbackName,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                KidStrings.dashboardSubtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: KidTokens.space2),
        ValueListenableBuilder<int>(
          valueListenable: NotificationInboxService.instance.unreadCount,
          builder: (context, count, _) => IconButton(
            onPressed: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
            tooltip: QuestBoardCopy.notifications,
            icon: Badge(
              isLabelVisible: count > 0,
              label: Text(count > 99 ? '99+' : '$count'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
            style: IconButton.styleFrom(
              backgroundColor: KidTokens.card,
              foregroundColor: KidTokens.midnight,
              side: const BorderSide(color: KidTokens.border),
              minimumSize: const Size(44, 44),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestCard(Task task) {
    return QuestCard(
      task: task,
      completing: _submittingTaskIds.contains(task.id),
      onComplete: () => _markDone(task),
      onViewProof: task.proofUrl?.isNotEmpty == true
          ? () => _showProof(task)
          : null,
    );
  }

  Widget _buildRewards(app_model.User? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: QuestBoardCopy.rewardShelf,
          badgeLabel: QuestBoardCopy.pointsShort(user?.points ?? 0),
          badgeColor: KidTokens.marigold,
        ),
        const SizedBox(height: KidTokens.space2),
        if (_rewards.isEmpty)
          const _CompactRewardEmpty()
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 560;
              final cardWidth = twoColumns
                  ? (constraints.maxWidth - KidTokens.space3) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: KidTokens.space3,
                runSpacing: KidTokens.space3,
                children: [
                  for (final reward in _rewards)
                    SizedBox(
                      width: cardWidth,
                      child: QuestRewardCard(
                        reward: reward,
                        points: user?.points ?? 0,
                        onRedeem: () => _redeemReward(reward),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildLockedScreen(app_model.User? user) {
    return Scaffold(
      backgroundColor: KidTokens.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(KidTokens.space6),
            child: Container(
              padding: const EdgeInsets.all(KidTokens.space6),
              decoration: BoxDecoration(
                color: KidTokens.card,
                borderRadius: BorderRadius.circular(KidTokens.radius2xl),
                border: Border.all(color: KidTokens.border),
                boxShadow: KidTokens.shadowMd,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: KidTokens.surfaceSky,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.nightlight_round,
                      size: 38,
                      color: KidTokens.sky700,
                    ),
                  ),
                  const SizedBox(height: KidTokens.space4),
                  Text(
                    QuestBoardCopy.quietTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: KidTokens.midnight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: KidTokens.space2),
                  Text(
                    QuestBoardCopy.quietBody,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: KidTokens.inkMuted,
                      height: KidTokens.lineHeightRelaxed,
                    ),
                  ),
                  const SizedBox(height: KidTokens.space5),
                  FilledButton(
                    onPressed: () => context.read<AuthProvider>().logout(),
                    child: const Text(QuestBoardCopy.logout),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _isLocked(app_model.UserSettings settings) {
    if (settings.lockAppAccess) return true;
    final now = DateTime.now();
    if (settings.quietHours && (now.hour >= 21 || now.hour < 7)) return true;
    return false;
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.badgeLabel,
    this.badgeColor,
  });

  final String title;
  final String? badgeLabel;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (badgeLabel != null) ...[
          const SizedBox(width: KidTokens.space2),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: KidTokens.space2,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: (badgeColor ?? KidTokens.sky).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(KidTokens.radiusFull),
              border: Border.all(
                color: (badgeColor ?? KidTokens.sky).withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              badgeLabel!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RoutineToggle extends StatelessWidget {
  const _RoutineToggle({
    required this.label,
    required this.trailing,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final String trailing;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: KidTokens.card,
      borderRadius: BorderRadius.circular(KidTokens.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: KidTokens.space4,
            vertical: KidTokens.space3,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KidTokens.radiusLg),
            border: Border.all(color: KidTokens.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.widgets_rounded,
                size: 20,
                color: KidTokens.sky700,
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                trailing,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: KidTokens.inkMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: KidTokens.space1),
              Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: KidTokens.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStatePanel extends StatelessWidget {
  const _EmptyStatePanel({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KidTokens.space4),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: KidTokens.surfaceSky,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            child: Icon(icon, color: KidTokens.sky700, size: 22),
          ),
          const SizedBox(height: KidTokens.space3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: KidTokens.inkMuted,
              height: KidTokens.lineHeightNormal,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: KidTokens.space3),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _CompactRewardEmpty extends StatelessWidget {
  const _CompactRewardEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(KidTokens.space3),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
        border: Border.all(color: KidTokens.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: KidTokens.surfaceMarigold,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            child: const Icon(
              Icons.card_giftcard_rounded,
              color: KidTokens.marigold700,
              size: 20,
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          Expanded(
            child: Text(
              QuestBoardCopy.noRewardsBody,
              style: theme.textTheme.bodySmall?.copyWith(
                color: KidTokens.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(
        KidTokens.space3,
        KidTokens.space2,
        KidTokens.space2,
        KidTokens.space2,
      ),
      decoration: BoxDecoration(
        color: KidTokens.surfaceCoral,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        border: Border.all(color: KidTokens.coral.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: KidTokens.coral700,
            size: 18,
          ),
          const SizedBox(width: KidTokens.space2),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: KidTokens.coral700,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(QuestBoardCopy.tryAgain),
          ),
        ],
      ),
    );
  }
}

class _ProofError extends StatelessWidget {
  const _ProofError();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(KidTokens.space5),
      decoration: BoxDecoration(
        color: KidTokens.surfaceCoral,
        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.broken_image_rounded,
            color: KidTokens.coral700,
            size: 40,
          ),
          const SizedBox(height: KidTokens.space2),
          Text(
            QuestBoardCopy.proofUnavailable,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: KidTokens.coral700,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
