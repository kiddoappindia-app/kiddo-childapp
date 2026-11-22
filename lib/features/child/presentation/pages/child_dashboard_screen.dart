import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/core/audio/victory_sound.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/avatar_moment.dart';
import 'package:kiddo_child/core/utils/photo_proof_capture.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/child/presentation/widgets/kid_floating_nav.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_card.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_day_strip.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_lane_switcher.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_reward_card.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_route_trail.dart';
import 'package:kiddo_child/features/child/presentation/widgets/quest_board/quest_task_style.dart';
import 'package:kiddo_child/features/gamification/domain/entities/gamification_event.dart';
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

/// The child's live dashboard, rebuilt as the Quest Atlas Quest Board.
///
/// Data flow is unchanged: tasks and rewards come from the existing services,
/// completion still routes through the same proof-photo flow, and every
/// destination keeps its existing route.
class ChildDashboardScreen extends StatefulWidget {
  const ChildDashboardScreen({super.key});

  @override
  State<ChildDashboardScreen> createState() => _ChildDashboardScreenState();
}

class _ChildDashboardScreenState extends State<ChildDashboardScreen>
    with WidgetsBindingObserver {
  static const int _navIndexBoard = 0;
  static const int _doneLanePreviewLimit = 10;

  List<Task> _tasks = [];
  List<Reward> _rewards = [];
  bool _loading = true;
  String? _error;
  int _navIndex = _navIndexBoard;
  int _selectedLane = 0;
  final Set<String> _completingTaskIds = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    // Deferred: GamificationProvider.initialize() notifies its listeners
    // synchronously, which is illegal while this widget is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initGamification();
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

  void _initGamification() {
    final gamification = context.read<GamificationProvider>();
    if (!gamification.initialized) {
      gamification.initialize();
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

  Future<void> _markDone(Task task) async {
    if (_completingTaskIds.contains(task.id)) return;
    setState(() => _completingTaskIds.add(task.id));
    try {
      await _confirmAndComplete(task);
    } finally {
      _completingTaskIds.remove(task.id);
      if (mounted) setState(() {});
    }
  }

  Future<void> _confirmAndComplete(Task task) async {
    final theme = Theme.of(context);
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(QuestBoardCopy.finishTitle),
        content: Text(
          QuestBoardCopy.finishBody(task.title),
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
            SnackBar(
              content: Text(QuestBoardCopy.photoCaptureFailed('$error')),
            ),
          );
        }
        return;
      }
      if (proofUrl == null || proofUrl.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(QuestBoardCopy.photoRequired)),
          );
        }
        return;
      }
    }

    if (!mounted) return;

    try {
      await TaskService.completeTask(task.id, proofUrl: proofUrl);
      await _loadData(silent: true);
      unawaited(VictorySound.play());
      if (mounted) {
        await showAvatarMoment(
          context,
          kind: AvatarMomentKind.win,
          title: 'Quest complete!',
          message: 'Nice work. Your family will review it soon.',
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(QuestBoardCopy.completeFailed('$error'))),
        );
      }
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
    final streak =
        gamification.streakInfo?.currentStreak ??
        gamification.progress?.streak ??
        user?.streak ??
        0;

    final today = DateTime.now();
    final todayTasks =
        _tasks
            .where(
              (task) =>
                  !task.isArchived &&
                  QuestTaskStyle.taskAppearsOnDay(task, today),
            )
            .toList()
          ..sort(QuestTaskStyle.compareForBoard);

    // The Active lane is today's board. Dated tasks from earlier days must not
    // linger there (recurring instances used to pile up forever); review and
    // done keep their history because those lanes are not a to-do list.
    final activeTasks = todayTasks.where((task) => task.isActive).toList()
      ..sort(QuestTaskStyle.compareForBoard);
    final reviewTasks =
        _tasks.where((task) => !task.isArchived && task.isReview).toList()
          ..sort(QuestTaskStyle.compareForBoard);
    final doneTasks =
        _tasks.where((task) => !task.isArchived && task.isDone).toList()
          ..sort(QuestTaskStyle.compareForDone);

    final lanes = <List<Task>>[
      activeTasks,
      reviewTasks,
      doneTasks.take(_doneLanePreviewLimit).toList(),
    ];
    final counts = <int>[
      activeTasks.length,
      reviewTasks.length,
      doneTasks.length,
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
            todayTasks: todayTasks,
            lanes: lanes,
            counts: counts,
            doneTotal: doneTasks.length,
            streak: streak,
          ),
        ),
      ),
      extendBody: true,
      bottomNavigationBar: KidFloatingNav(
        currentIndex: _navIndex,
        items: const [
          KidFloatingNavItem(
            icon: Icons.dashboard_outlined,
            activeIcon: Icons.dashboard_rounded,
            label: QuestBoardCopy.navBoard,
            route: AppRoutes.childDashboard,
          ),
          KidFloatingNavItem(
            icon: Icons.school_outlined,
            activeIcon: Icons.school_rounded,
            label: QuestBoardCopy.school,
            route: AppRoutes.school,
          ),
          KidFloatingNavItem(
            icon: Icons.sports_esports_outlined,
            activeIcon: Icons.sports_esports_rounded,
            label: KidStrings.games,
            route: AppRoutes.games,
          ),
          KidFloatingNavItem(
            icon: Icons.shopping_bag_outlined,
            activeIcon: Icons.shopping_bag_rounded,
            label: KidStrings.shop,
            route: AppRoutes.shop,
          ),
          KidFloatingNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: KidStrings.profile,
            route: AppRoutes.settings,
          ),
        ],
        onTap: (index) {
          if (index == _navIndexBoard) {
            setState(() => _navIndex = _navIndexBoard);
            return;
          }
          setState(() => _navIndex = index);
          final routes = [
            AppRoutes.childDashboard,
            AppRoutes.school,
            AppRoutes.games,
            AppRoutes.shop,
            AppRoutes.settings,
          ];
          Navigator.pushNamed(context, routes[index]).then((_) {
            if (mounted) setState(() => _navIndex = _navIndexBoard);
          });
        },
      ),
    );
  }

  Widget _buildBody({
    required app_model.User? user,
    required app_model.UserSettings settings,
    required List<Task> todayTasks,
    required List<List<Task>> lanes,
    required List<int> counts,
    required int doneTotal,
    required int streak,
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

    final wideBoard =
        MediaQuery.sizeOf(context).width >= KidTokens.breakpointMd;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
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
                    _buildHeader(context, user),
                    const SizedBox(height: KidTokens.space4),
                    QuestDayStrip(tasks: _tasks, streak: streak),
                    const SizedBox(height: KidTokens.space3),
                    QuestRouteTrail(
                      todayTasks: todayTasks,
                      animate: settings.animationsEnabled,
                      onOpenActiveLane: () => setState(() => _selectedLane = 0),
                    ),
                    const SizedBox(height: KidTokens.space6),
                    _SectionHeading(
                      title: QuestBoardCopy.boardTitle,
                      subtitle: QuestBoardCopy.boardSubtitle,
                      badgeLabel: QuestBoardCopy.openCount(
                        counts[0] + counts[1],
                      ),
                      badgeColor: KidTokens.sky,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: KidTokens.space3),
                      _InlineErrorBanner(
                        message: QuestBoardCopy.loadErrorHint,
                        onRetry: () => _loadData(silent: true),
                      ),
                    ],
                    const SizedBox(height: KidTokens.space3),
                    if (wideBoard)
                      _buildWideBoard(lanes, counts, doneTotal)
                    else
                      _buildPhoneBoard(lanes, counts, doneTotal),
                    const SizedBox(height: KidTokens.space6),
                    _buildRewards(user),
                    const SizedBox(height: KidTokens.space6),
                    const _MomentumSection(),
                    const SizedBox(height: KidTokens.space24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, app_model.User? user) {
    final canCustomizeAvatar = user?.settings.avatarCustomization ?? true;
    final avatarEmoji = _avatarEmoji(user?.avatar);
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
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: KidTokens.surfaceSky,
                    shape: BoxShape.circle,
                    border: Border.all(color: KidTokens.sky, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      avatarEmoji ?? initial,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: KidTokens.midnight,
                            fontWeight: FontWeight.w800,
                          ),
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

  Widget _buildPhoneBoard(
    List<List<Task>> lanes,
    List<int> counts,
    int doneTotal,
  ) {
    final laneTasks = lanes[_selectedLane];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        QuestLaneSwitcher(
          selectedIndex: _selectedLane,
          counts: counts,
          onChanged: (index) => setState(() => _selectedLane = index),
        ),
        const SizedBox(height: KidTokens.space3),
        if (_selectedLane == 2 && doneTotal > laneTasks.length)
          Padding(
            padding: const EdgeInsets.only(bottom: KidTokens.space2),
            child: Text(
              QuestBoardCopy.showingLatest(laneTasks.length, doneTotal),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
            ),
          ),
        if (laneTasks.isEmpty)
          _buildEmptyLane(_selectedLane)
        else
          ...laneTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: KidTokens.space3),
              child: _buildQuestCard(task),
            ),
          ),
      ],
    );
  }

  Widget _buildWideBoard(
    List<List<Task>> lanes,
    List<int> counts,
    int doneTotal,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < lanes.length; index++) ...[
          if (index > 0) const SizedBox(width: KidTokens.space3),
          Expanded(
            child: _LaneColumn(
              lane: QuestLane.values[index],
              tasks: lanes[index],
              count: counts[index],
              doneTotal: doneTotal,
              emptyState: _buildEmptyLane(index, compact: true),
              cardBuilder: _buildQuestCard,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuestCard(Task task) {
    return QuestCard(
      task: task,
      completing: _completingTaskIds.contains(task.id),
      onComplete: () => _markDone(task),
      onViewProof: task.proofUrl?.isNotEmpty == true
          ? () => _showProof(task)
          : null,
    );
  }

  Widget _buildEmptyLane(int lane, {bool compact = false}) {
    switch (lane) {
      case 0:
        final noQuestsAtAll = _tasks.isEmpty;
        return _EmptyStatePanel(
          icon: noQuestsAtAll ? Icons.explore_rounded : Icons.checklist_rounded,
          title: noQuestsAtAll
              ? QuestBoardCopy.addFirstQuest
              : QuestBoardCopy.noActiveQuests,
          body: noQuestsAtAll
              ? QuestBoardCopy.addFirstQuestBody
              : QuestBoardCopy.noActiveQuestsBody,
          actionLabel: noQuestsAtAll
              ? QuestBoardCopy.refreshBoard
              : QuestBoardCopy.browseGames,
          onAction: noQuestsAtAll
              ? () => _loadData()
              : () => Navigator.pushNamed(context, AppRoutes.games),
          compact: compact,
        );
      case 1:
        return _EmptyStatePanel(
          icon: Icons.hourglass_empty_rounded,
          title: QuestBoardCopy.noReviewQuests,
          body: QuestBoardCopy.noReviewQuestsBody,
          compact: compact,
        );
      default:
        return _EmptyStatePanel(
          icon: Icons.emoji_events_outlined,
          title: QuestBoardCopy.noDoneQuests,
          body: QuestBoardCopy.noDoneQuestsBody,
          compact: compact,
        );
    }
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
        const SizedBox(height: KidTokens.space3),
        if (_rewards.isEmpty)
          const _EmptyStatePanel(
            icon: Icons.card_giftcard_rounded,
            title: QuestBoardCopy.noRewards,
            body: QuestBoardCopy.noRewardsBody,
          )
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

  /// Web signups may store an emoji; mobile avatars use catalog ids.
  String? _avatarEmoji(String? value) {
    final avatar = value?.trim();
    if (avatar == null || avatar.isEmpty) return null;
    return avatar.runes.length <= 2 ? avatar : null;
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
    this.subtitle,
    this.badgeLabel,
    this.badgeColor,
  });

  final String title;
  final String? subtitle;
  final String? badgeLabel;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: KidTokens.inkMuted,
                  ),
                ),
            ],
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

class _LaneColumn extends StatelessWidget {
  const _LaneColumn({
    required this.lane,
    required this.tasks,
    required this.count,
    required this.doneTotal,
    required this.emptyState,
    required this.cardBuilder,
  });

  final QuestLane lane;
  final List<Task> tasks;
  final int count;
  final int doneTotal;
  final Widget emptyState;
  final Widget Function(Task task) cardBuilder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = QuestTaskStyle.accentForLane(lane);
    final label = switch (lane) {
      QuestLane.active => QuestBoardCopy.laneActive,
      QuestLane.review => QuestBoardCopy.laneReview,
      QuestLane.done => QuestBoardCopy.laneDone,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: KidTokens.inkMuted,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: KidTokens.space2),
        if (lane == QuestLane.done && doneTotal > tasks.length)
          Padding(
            padding: const EdgeInsets.only(bottom: KidTokens.space2),
            child: Text(
              QuestBoardCopy.showingLatest(tasks.length, doneTotal),
              style: theme.textTheme.labelSmall?.copyWith(
                color: KidTokens.inkMuted,
              ),
            ),
          ),
        if (tasks.isEmpty)
          emptyState
        else
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: KidTokens.space3),
              child: cardBuilder(task),
            ),
          ),
      ],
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
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? KidTokens.space3 : KidTokens.space4),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.border),
      ),
      child: Column(
        crossAxisAlignment: compact
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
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
            textAlign: compact ? TextAlign.start : TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            body,
            textAlign: compact ? TextAlign.start : TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: KidTokens.inkMuted,
              height: KidTokens.lineHeightNormal,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: KidTokens.space3),
            Align(
              alignment: compact ? Alignment.centerLeft : Alignment.center,
              child: TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ),
          ],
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

class _MomentumSection extends StatelessWidget {
  const _MomentumSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<GamificationProvider>(
      builder: (context, provider, _) {
        final progress = provider.progress;
        final ongoingEvents = provider.events
            .where((event) => event.isOngoing)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeading(
              title: QuestBoardCopy.momentum,
              badgeColor: KidTokens.leaf,
            ),
            const SizedBox(height: KidTokens.space3),
            if (progress != null)
              _MomentumCard(
                progress: progress,
                achievements: provider.unlockedAchievementCount,
                badges: provider.unlockedBadgeCount,
                challenges: provider.activeChallengeCount,
                ongoingEvents: ongoingEvents,
              )
            else if (provider.loading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(KidTokens.space5),
                decoration: BoxDecoration(
                  color: KidTokens.card,
                  borderRadius: BorderRadius.circular(KidTokens.radiusXl),
                  border: Border.all(color: KidTokens.border),
                ),
                child: const Center(child: CircularProgressIndicator()),
              )
            else
              _EmptyStatePanel(
                icon: Icons.trending_up_rounded,
                title: QuestBoardCopy.progressUnavailable,
                body: QuestBoardCopy.loadErrorBody,
                actionLabel: QuestBoardCopy.tryAgain,
                onAction: () => provider.initialize(),
              ),
          ],
        );
      },
    );
  }
}

class _MomentumCard extends StatelessWidget {
  const _MomentumCard({
    required this.progress,
    required this.achievements,
    required this.badges,
    required this.challenges,
    required this.ongoingEvents,
  });

  final PlayerProgress progress;
  final int achievements;
  final int badges;
  final int challenges;
  final List<GamificationEventData> ongoingEvents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = progress.level;
    final title = progress.title;
    final xp = progress.xp;
    final nextLevelXp = progress.nextLevelXP;
    final levelProgress = progress.levelProgress;
    final xpToNextLevel = progress.xpToNextLevel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KidTokens.space4),
      decoration: BoxDecoration(
        color: KidTokens.card,
        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
        border: Border.all(color: KidTokens.border),
        boxShadow: KidTokens.shadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: KidTokens.midnight,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$level',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: KidTokens.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${QuestBoardCopy.level} $level · $title',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '$xp / $nextLevelXp ${QuestBoardCopy.xp}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: KidTokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                QuestBoardCopy.pointsShort(progress.points),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: KidTokens.marigold700,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          ClipRRect(
            borderRadius: BorderRadius.circular(KidTokens.radiusFull),
            child: LinearProgressIndicator(
              value: levelProgress,
              minHeight: 10,
              backgroundColor: KidTokens.cloud200,
              color: KidTokens.sky,
            ),
          ),
          const SizedBox(height: KidTokens.space1),
          Text(
            '$xpToNextLevel ${QuestBoardCopy.xpToNextLevel}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: KidTokens.inkMuted,
            ),
          ),
          const SizedBox(height: KidTokens.space3),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  icon: Icons.emoji_events_rounded,
                  value: '$achievements',
                  label: QuestBoardCopy.achievements,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.achievementsV2),
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _MiniStat(
                  icon: Icons.military_tech_rounded,
                  value: '$badges',
                  label: QuestBoardCopy.badges,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.badges),
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _MiniStat(
                  icon: Icons.flag_rounded,
                  value: '$challenges',
                  label: QuestBoardCopy.challenges,
                  onTap: () =>
                      Navigator.pushNamed(context, AppRoutes.challenges),
                ),
              ),
            ],
          ),
          if (ongoingEvents.isNotEmpty) ...[
            const SizedBox(height: KidTokens.space3),
            for (final event in ongoingEvents)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: KidTokens.space2),
                padding: const EdgeInsets.all(KidTokens.space3),
                decoration: BoxDecoration(
                  color: KidTokens.surfaceMarigold,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                  border: Border.all(
                    color: KidTokens.marigold.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      color: KidTokens.marigold700,
                      size: 20,
                    ),
                    const SizedBox(width: KidTokens.space2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            event.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: KidTokens.midnight,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            QuestBoardCopy.eventMultiplier(
                              event.typeLabel,
                              event.multiplier,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: KidTokens.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: '$label, $value',
      child: Material(
        color: KidTokens.card.withValues(alpha: 0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KidTokens.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: KidTokens.space1,
              vertical: KidTokens.space2,
            ),
            decoration: BoxDecoration(
              color: KidTokens.background,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
              border: Border.all(color: KidTokens.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: KidTokens.sky700, size: 20),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: KidTokens.inkMuted,
                    letterSpacing: KidTokens.trackingNormal,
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
