import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/auth/presentation/pages/login_screen.dart';
import 'package:kiddo_child/features/auth/presentation/pages/register_screen.dart';
import 'package:kiddo_child/features/child/presentation/pages/child_dashboard_screen.dart';
import 'package:kiddo_child/features/child/presentation/pages/home.dart';
import 'package:kiddo_child/features/child/presentation/pages/activity_feed_screen.dart';
import 'package:kiddo_child/features/rewards/presentation/pages/reward_store_screen.dart';
import 'package:kiddo_child/features/rewards/presentation/pages/store_item_detail_screen.dart';
import 'package:kiddo_child/features/avatar/presentation/pages/avatar_selection_screen.dart';
import 'package:kiddo_child/features/avatar/presentation/pages/avatar_studio_screen.dart';
import 'package:kiddo_child/features/avatar/presentation/pages/inventory_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/games_hub_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/chess_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/math_blitz_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/memory_match_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/brain_break_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/focus_timer_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/knowledge_quest_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/online_games_screen.dart';
import 'package:kiddo_child/features/games/presentation/pages/pattern_tap_screen.dart';
import 'package:kiddo_child/features/gamification/presentation/pages/quest_map_screen.dart';
import 'package:kiddo_child/features/gamification/presentation/pages/achievements_screen.dart';
import 'package:kiddo_child/features/gamification/presentation/pages/badges_screen.dart';
import 'package:kiddo_child/features/gamification/presentation/pages/challenges_screen.dart';
import 'package:kiddo_child/features/gamification/presentation/pages/missions_screen.dart';
import 'package:kiddo_child/features/leaderboard/presentation/pages/family_leaderboard_screen.dart';
import 'package:kiddo_child/features/settings/presentation/pages/settings_screen.dart';
import 'package:kiddo_child/features/notifications/presentation/pages/notification_preferences_screen.dart';
import 'package:kiddo_child/features/notifications/presentation/pages/notification_center_screen.dart';
import 'package:kiddo_child/features/tasks/presentation/pages/task_journey_screen.dart';
import 'package:kiddo_child/features/store/presentation/pages/child_store_screen.dart';
import 'package:kiddo_child/features/school/presentation/pages/school_tab_screen.dart';
import 'package:kiddo_child/features/achievements/presentation/pages/achievements_v2_screen.dart';
import 'package:kiddo_child/features/streaks/presentation/pages/streaks_screen.dart';
import 'package:kiddo_child/features/pet/presentation/pages/pet_care_screen.dart';
import 'package:kiddo_child/features/virtual_home/presentation/pages/virtual_home_screen.dart';
import 'package:kiddo_child/features/world_map/presentation/pages/world_map_screen.dart';
import 'package:kiddo_child/features/daily_journey/presentation/pages/daily_journey_screen.dart';
import 'package:kiddo_child/features/events/presentation/pages/event_participation_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String childDashboard = '/child-dashboard';
  static const String home = '/home';
  static const String activityFeed = '/activity-feed';
  static const String rewardStore = '/reward-store';
  static const String storeItemDetail = '/store-item-detail';
  static const String avatarSelection = '/avatar-selection';
  static const String avatarStudio = '/avatar-studio';
  static const String inventory = '/inventory';
  static const String gamesHub = '/games-hub';
  // Aliases used by the bottom navigation (previously unregistered dead taps).
  static const String games = '/games';
  static const String shop = '/shop';
  static const String school = '/school';
  static const String chess = '/chess';
  static const String mathBlitz = '/math-blitz';
  static const String memoryMatch = '/memory-match';
  static const String brainBreak = '/brain-break';
  static const String focusTimer = '/focus-timer';
  static const String knowledgeQuest = '/knowledge-quest';
  static const String onlineGames = '/online-games';
  static const String patternTap = '/pattern-tap';
  static const String questMap = '/quest-map';
  static const String achievements = '/achievements';
  static const String badges = '/badges';
  static const String challenges = '/challenges';
  static const String missions = '/missions';
  static const String leaderboard = '/leaderboard';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String notificationPreferences = '/notification-preferences';
  static const String taskJourney = '/task-journey';
  static const String storeV2 = '/store-v2';
  static const String achievementsV2 = '/achievements-v2';
  static const String streaks = '/streaks';
  static const String petCare = '/pet-care';
  static const String virtualHome = '/virtual-home';
  static const String worldMap = '/world-map';
  static const String dailyJourney = '/daily-journey';
  static const String eventParticipation = '/event-participation';

  static Map<String, WidgetBuilder> get routes => {
    splash: (context) => const _SplashScreen(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    childDashboard: (context) => const ChildDashboardScreen(),
    home: (context) => const HomeScreen(),
    activityFeed: (context) => const ActivityFeedScreen(),
    rewardStore: (context) => const RewardStoreScreen(),
    storeItemDetail: (context) => StoreItemDetailScreen(
      itemId: ModalRoute.of(context)?.settings.arguments as String? ?? '',
    ),
    avatarSelection: (context) => const AvatarSelectionScreen(),
    avatarStudio: (context) => const AvatarStudioScreen(),
    inventory: (context) => const InventoryScreen(),
    gamesHub: (context) => const GamesHubScreen(),
    games: (context) => const GamesHubScreen(),
    chess: (context) => const ChessScreen(),
    mathBlitz: (context) => const MathBlitzScreen(),
    memoryMatch: (context) => const MemoryMatchScreen(),
    brainBreak: (context) => const BrainBreakScreen(),
    focusTimer: (context) => const FocusTimerScreen(),
    knowledgeQuest: (context) => const KnowledgeQuestScreen(),
    onlineGames: (context) => const OnlineGamesScreen(),
    patternTap: (context) => const PatternTapScreen(),
    questMap: (context) => const QuestMapScreen(),
    achievements: (context) => const AchievementsScreen(),
    badges: (context) => const BadgesScreen(),
    challenges: (context) => const ChallengesScreen(),
    missions: (context) => const MissionsScreen(),
    leaderboard: (context) => const FamilyLeaderboardScreen(),
    settings: (context) => const SettingsScreen(),
    notifications: (context) => const NotificationCenterScreen(),
    notificationPreferences: (context) =>
        const NotificationPreferencesScreen(),
    taskJourney: (context) => const TaskJourneyScreen(),
    storeV2: (context) => const ChildStoreScreen(),
    shop: (context) => const ChildStoreScreen(),
    school: (context) => const SchoolTabScreen(),
    achievementsV2: (context) => const AchievementsV2Screen(),
    streaks: (context) => const StreaksScreen(),
    petCare: (context) => const PetCareScreen(),
    virtualHome: (context) => const VirtualHomeScreen(),
    worldMap: (context) => const WorldMapScreen(),
    dailyJourney: (context) => const DailyJourneyScreen(),
    eventParticipation: (context) => const EventParticipationScreen(),
  };
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();

  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToLogin();
  }

  Future<void> _navigateToLogin() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Watchdog: never hang on the splash. Wait up to 5s for session restore,
    // then continue with whatever auth state we have.
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (authProvider.loading && DateTime.now().isBefore(deadline)) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
    }

    _navigate(authProvider);
  }

  void _navigate(AuthProvider authProvider) {
    if (!mounted) return;
    if (authProvider.isLoggedIn) {
      Navigator.pushReplacementNamed(context, AppRoutes.childDashboard);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KidTokens.cloud,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Soft radial glow that fades in behind the mark.
                Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            KidTokens.marigold.withValues(alpha: 0.28),
                            KidTokens.marigold.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 650.ms, delay: 120.ms)
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1, 1),
                      duration: 900.ms,
                      curve: Curves.easeOutCubic,
                    ),
                // Brand mark reveal: scale + fade followed by a light sweep.
                ClipRRect(
                      borderRadius: BorderRadius.circular(KidTokens.radius2xl),
                      child: Image.asset(
                        'assets/branding/app_icon.png',
                        width: 150,
                        height: 150,
                        filterQuality: FilterQuality.high,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 450.ms)
                    .scale(
                      begin: const Offset(0.72, 0.72),
                      end: const Offset(1, 1),
                      duration: 850.ms,
                      curve: Curves.easeOutBack,
                    )
                    .shimmer(
                      duration: 1200.ms,
                      delay: 650.ms,
                      color: KidTokens.white.withValues(alpha: 0.75),
                    ),
              ],
            ),
            const SizedBox(height: KidTokens.space6),
            const Text(
                  'KidDo!',
                  style: TextStyle(
                    fontFamily: KidTokens.fontDisplay,
                    fontSize: KidTokens.fontSize3xl,
                    fontWeight: FontWeight.w800,
                    letterSpacing:
                        KidTokens.fontSize3xl * KidTokens.trackingTight,
                    color: KidTokens.midnight,
                  ),
                )
                .animate()
                .fadeIn(duration: 500.ms, delay: 450.ms)
                .slideY(
                  begin: 0.35,
                  end: 0,
                  duration: 600.ms,
                  curve: Curves.easeOutCubic,
                ),
            const SizedBox(height: KidTokens.space2),
            Text(
              'Loading your adventure…',
              style: TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: KidTokens.fontSizeSm,
                fontWeight: FontWeight.w600,
                color: KidTokens.inkMuted,
              ),
            ).animate().fadeIn(duration: 500.ms, delay: 700.ms),
          ],
        ),
      ),
    );
  }
}
