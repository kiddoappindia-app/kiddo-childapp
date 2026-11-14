/// Centralized API endpoint definitions.
///
/// All API communication must flow through `core/api/api_service.dart`.
/// Endpoint path strings are declared here so feature data sources never
/// hard-code routes.
class Endpoints {
  Endpoints._();

  // ─── Auth ─────────────────────────────────────────────────────────────
  static const String authLogin = '/auth/login';
  static const String authFirebase = '/auth/firebase';
  static const String authMobileLogin = '/mobile/auth/login';
  static const String authRefresh = '/auth/refresh';
  static const String authMe = '/auth/me';
  static const String authParentRegister = '/auth/parent/register';
  static const String authChildrenLogin = '/auth/children/login';
  static const String authChangePassword = '/auth/change-password';

  static String authChildren() => '/auth/children';
  static String userRegenerateCode(String childId) =>
      '/users/$childId/regenerate-code';

  // ─── Users ────────────────────────────────────────────────────────────
  static const String usersMe = '/users/me';
  static const String usersMeClaimScroll = '/users/me/claim-scroll';
  static const String usersMeNotificationToken = '/users/me/notification-token';
  static const String usersFamily = '/users/family';

  static String userById(String childId) => '/users/$childId';

  // ─── Tasks ────────────────────────────────────────────────────────────
  static const String tasks = '/tasks';
  static const String tasksStats = '/tasks/stats';
  static const String tasksSeedStock = '/tasks/seed-stock';

  static String taskById(String taskId) => '/tasks/$taskId';

  // ─── Rewards ──────────────────────────────────────────────────────────
  static const String rewards = '/rewards';

  static String rewardById(String rewardId) => '/rewards/$rewardId';
  static String rewardRedeem(String rewardId) => '/rewards/$rewardId/redeem';

  // ─── Wallet ───────────────────────────────────────────────────────────
  static const String wallet = '/wallet';
  static const String walletRules = '/wallet/rules';
  static const String walletCampaigns = '/wallet/campaigns';
  static const String walletAward = '/wallet/award';
  static const String walletSpend = '/wallet/spend';
  static const String walletConvert = '/wallet/convert';
  static const String walletCalculate = '/wallet/calculate';
  static const String walletValidate = '/wallet/validate';
  static const String walletRefund = '/wallet/refund';
  static const String walletReverse = '/wallet/reverse';
  static const String walletEvents = '/wallet/events';
  static const String walletGiftCoins = '/wallet/gift/coins';
  static const String walletGiftPoints = '/wallet/gift/points';

  static String walletById(String childId) => '/wallet/$childId';
  static String walletRuleByAction(String action) => '/wallet/rules/$action';
  static String walletConversionRequest(String requestId) =>
      '/wallet/conversion-requests/$requestId';
  static String walletConversionApprove(String requestId) =>
      '/wallet/conversions/$requestId/approve';
  static String walletConversionReject(String requestId) =>
      '/wallet/conversions/$requestId/reject';
  static String walletAdjust(String childId) => '/wallet/$childId/adjust';
  static String walletStatus(String childId) => '/wallet/$childId/status';

  // ─── Avatar ───────────────────────────────────────────────────────────
  static const String avatar = '/avatar';
  static const String avatarCategories = '/avatar/categories';
  static const String avatarItems = '/avatar/items';
  static const String avatarStore = '/avatar/store';
  static const String avatarInventory = '/avatar/inventory';
  static const String avatarInventoryFull = '/avatar/inventory/full';
  static const String avatarBuy = '/avatar/buy';
  static const String avatarEquip = '/avatar/equip';
  static const String avatarMigrate = '/avatar/migrate';

  static String avatarItemsByCategory(String categoryId) =>
      '/avatar/items?categoryId=$categoryId';

  // ─── Store ────────────────────────────────────────────────────────────
  static const String storeCategories = '/store/categories';
  static const String storeItemsFeatured = '/store/items/featured';
  static const String storeItemsSeasonal = '/store/items/seasonal';
  static const String storeItemsRecent = '/store/items/recent?limit=';
  static const String storeInventoryEquipped = '/store/inventory/equipped';
  static const String storeApprovalsPending = '/store/approvals/pending';
  static const String storePurchase = '/store/purchase';
  static const String storePurchaseRequest = '/store/purchase/request';
  static const String storeGift = '/store/gift';

  static String storeItemById(String itemId) => '/store/items/$itemId';
  static String storeItems(String query) => '/store/items?$query';
  static String storeInventoryEquip(String purchasedItemId) =>
      '/store/inventory/$purchasedItemId/equip';
  static String storeInventoryUnequip(String purchasedItemId) =>
      '/store/inventory/$purchasedItemId/unequip';
  static String storeApprovalApprove(String approvalId) =>
      '/store/approvals/$approvalId/approve';
  static String storeApprovalReject(String approvalId) =>
      '/store/approvals/$approvalId/reject';
  static String storeApprovalCancel(String approvalId) =>
      '/store/approvals/$approvalId/cancel';

  // ─── Legacy Shop ──────────────────────────────────────────────────────
  static const String shopItems = '/shop/items';
  static const String shopPurchase = '/shop/purchase';
  static const String shopEquip = '/shop/equip';

  // ─── Management (parent) ──────────────────────────────────────────────
  static const String managementParentWallets = '/management/parent/wallets';
  static const String managementParentApprovals =
      '/management/parent/approvals';
  static const String managementParentGiftCoins =
      '/management/parent/gift/coins';
  static const String managementParentGiftPoints =
      '/management/parent/gift/points';
  static const String managementParentNotify = '/management/parent/notify';
  static const String managementParentCustomRewards =
      '/management/parent/custom-rewards';
  static const String managementNotificationsPreferences =
      '/management/notifications/preferences';

  static String managementParentWallet(String childId) =>
      '/management/parent/wallets/$childId';
  static String managementParentWalletPolicy(String childId) =>
      '/management/parent/wallet/$childId/policy';
  static String managementParentWalletCoins(String childId) =>
      '/management/parent/wallets/$childId/coins';
  static String managementParentWalletRewards(String childId) =>
      '/management/parent/wallets/$childId/rewards';
  static String managementCustomRewardById(String rewardId) =>
      '/management/parent/custom-rewards/$rewardId';

  // ─── Management (admin) ───────────────────────────────────────────────
  static const String managementAdminAnalytics = '/management/admin/analytics';
  static const String managementAdminEconomy = '/management/admin/economy';
  static const String managementAdminRules = '/management/admin/rules';
  static const String managementAdminSettings = '/management/admin/settings';

  static String managementAdminRule(String id) => '/management/admin/rules/$id';
  static String managementAdminSetting(String key) =>
      '/management/admin/settings/$key';

  // ─── Management (teacher) ─────────────────────────────────────────────
  static const String managementTeacherStudents =
      '/management/teacher/students';
  static const String managementTeacherLeaderboard =
      '/management/teacher/leaderboard';

  // ─── Teacher ──────────────────────────────────────────────────────────
  static const String teacherLogin = '/teacher/login';
  static const String teacherActivate = '/teacher/activate';
  static const String teacherDashboard = '/teacher/dashboard';
  static const String teacherClasses = '/teacher/classes';
  static const String teacherMyTeacher = '/teacher/my-teacher';
  static const String teacherProfile = '/teacher/profile';
  static const String teacherTasks = '/teacher/tasks';
  static const String teacherBonus = '/teacher/bonus';

  static String teacherClassById(String classId) => '/teacher/classes/$classId';
  static String teacherClassStudents(String classId) =>
      '/teacher/classes/$classId/students';
  static String teacherClassInvite(String classId) =>
      '/teacher/classes/$classId/invite';
  static String teacherClassStudentRemove(String classId, String childId) =>
      '/teacher/classes/$classId/students/$childId';
  static String teacherLeaderboard(String classId) =>
      '/teacher/leaderboard/$classId';

  // ─── Gamification ─────────────────────────────────────────────────────
  static const String gamificationProgress = '/gamification/progress';
  static const String gamificationAchievements = '/gamification/achievements';
  static const String gamificationBadges = '/gamification/badges';
  static const String gamificationMissions = '/gamification/missions';
  static const String gamificationStreak = '/gamification/streak';
  static const String gamificationStreakUpdate = '/gamification/streak/update';
  static const String gamificationLoginReward = '/gamification/login-reward';
  static const String gamificationMilestonesEvaluate =
      '/gamification/milestones/evaluate';
  static const String gamificationXp = '/gamification/xp';
  static const String gamificationEventsActive = '/gamification/events/active';

  static String gamificationChallenges([String query = '']) =>
      '/gamification/challenges$query';
  static String gamificationChallengesActive([String query = '']) =>
      '/gamification/challenges/active$query';

  // ─── Analytics ────────────────────────────────────────────────────────
  static const String analyticsFamily = '/analytics/family';
  static const String analyticsAdminApprovalStats =
      '/analytics/admin/approval-stats';
  static const String analyticsTeacherClassActivity =
      '/analytics/teacher/class-activity';

  static String analyticsParentSpending(String period) =>
      '/analytics/parent/spending?period=$period';
  static String analyticsTeacherTopStudents(Object limit) =>
      '/analytics/teacher/top-students?limit=$limit';

  // ─── Leaderboard / activity / misc ────────────────────────────────────
  static const String leaderboard = '/leaderboard';
  static const String activity = '/activity';
  static const String moodsFamily = '/moods/family';
  static const String health = '/health';
  static const String interactions = '/interactions';
  static const String issues = '/issues';

  // ─── Powerups / games ─────────────────────────────────────────────────
  static const String powerupsBrainBreakTip = '/powerups/brain-break/tip';
  static const String powerupsBrainBreakComplete =
      '/powerups/brain-break/complete';
  static const String powerupsKnowledgeQuest = '/powerups/knowledge-quest';
  static const String powerupsKnowledgeQuestAnswer =
      '/powerups/knowledge-quest/answer';

  static String powerupsFocusComplete([String query = '']) =>
      '/powerups/focus/complete$query';

  // ─── Management (parent) extensions ────────────────────────────────────
  static String managementParentConversionApprove(String id) =>
      '/management/parent/conversions/$id/approve';
  static String managementParentConversionReject(String id) =>
      '/management/parent/conversions/$id/reject';
  static String managementParentPurchaseApprove(String id) =>
      '/management/parent/purchases/$id/approve';
  static String managementParentPurchaseReject(String id) =>
      '/management/parent/purchases/$id/reject';
  static String managementParentCustomRewardDisable(String id) =>
      '/management/parent/custom-rewards/$id/disable';
  static String managementParentWalletLimit(String childId) =>
      '/management/parent/wallet/$childId/limit';
  static String managementParentWalletFreeze(String childId) =>
      '/management/parent/wallet/$childId/freeze';
  static String managementParentWalletUnfreeze(String childId) =>
      '/management/parent/wallet/$childId/unfreeze';
  static String managementParentWalletAnalyticsWeekly(String childId) =>
      '/management/parent/wallets/$childId/analytics/weekly';
  static String managementParentWalletAnalyticsMonthly(String childId) =>
      '/management/parent/wallets/$childId/analytics/monthly';
  static String managementParentWalletAnalyticsSpending(String childId) =>
      '/management/parent/wallets/$childId/analytics/spending';
  static String managementParentWalletAnalyticsGrowth(String childId) =>
      '/management/parent/wallets/$childId/analytics/growth';
  static String managementParentWalletAnalyticsGifts(String childId) =>
      '/management/parent/wallets/$childId/analytics/gifts';

  // ─── Management (teacher) extensions ───────────────────────────────────
  static String managementTeacherStudentWallet(String studentId) =>
      '/management/teacher/students/$studentId/wallet';
  static String managementTeacherStudentRewards(String studentId) =>
      '/management/teacher/students/$studentId/rewards';

  // ─── Management (admin) extensions ─────────────────────────────────────
  static const String managementAdminNotificationsBulk =
      '/management/admin/notifications/bulk';

  // ─── Analytics extensions ──────────────────────────────────────────────
  static String analyticsParentWalletGrowth(String childId, {int days = 30}) =>
      '/analytics/parent/wallet-growth/$childId?days=$days';
  static String analyticsAdminConversionTrends({int days = 30}) =>
      '/analytics/admin/conversion-trends?days=$days';

  // ─── Gamification extensions ───────────────────────────────────────────
  static const String gamificationAchievementsEvaluate =
      '/gamification/achievements/evaluate';
  static String gamificationChallengeClaim(String id) =>
      '/gamification/challenges/$id/claim';
  static String gamificationMissionComplete(String id) =>
      '/gamification/missions/$id/complete';
  static String gamificationLeaderboard({String type = 'xp', int limit = 50}) =>
      '/gamification/leaderboard?type=$type&limit=$limit';

  // ─── Store extensions ──────────────────────────────────────────────────
  static const String storeApprovals = '/store/approvals';
  static const String storeInventory = '/store/inventory';

  // ─── Wallet extensions ─────────────────────────────────────────────────
  static const String walletConversionRequests = '/wallet/conversion-requests';
  static const String walletTransactions = '/wallet/transactions';

  // ─── Games ─────────────────────────────────────────────────────────────
  static String gamesChessReward() => '/games/chess/reward';
  static String gamesMathReward() => '/games/math/reward';
  static String gamesMemoryReward() => '/games/memory/reward';
  static String gamesPatternReward() => '/games/pattern/reward';

  // ─── Leaderboard types ────────────────────────────────────────────────
  static String leaderboardByType(String type, {String? school}) {
    switch (type) {
      case 'global':
        return '/leaderboard?type=global';
      case 'school':
        return '/leaderboard?type=school&school=${Uri.encodeComponent(school ?? '')}';
      default:
        return leaderboard;
    }
  }

  // ─── Auth (Phase 3) ──────────────────────────────────────────────────
  static const String authChildPinLogin = '/auth/children/pin-login';
  static const String authSessions = '/auth/sessions';
  static String authRevokeSession(String sessionId) =>
      '/auth/sessions/$sessionId';
  static String authChildPin(String childId) => '/auth/children/$childId/pin';
  static String authChildPinReset(String childId) =>
      '/auth/children/$childId/pin/reset';
  static String authChildUpdate(String childId) => '/auth/children/$childId';
  static String authChildDelete(String childId) => '/auth/children/$childId';
  static String authChildArchive(String childId) =>
      '/auth/children/$childId/archive';
  static String authChildDisableLogin(String childId) =>
      '/auth/children/$childId/disable-login';
  static String authChildTransfer(String childId) =>
      '/auth/children/$childId/transfer';

  // ─── Pairing ─────────────────────────────────────────────────────────
  static const String pairingCodeGenerate = '/pairing/code/generate';
  static const String pairingQrGenerate = '/pairing/qr/generate';
  static const String pairingCodeValidate = '/pairing/code/validate';
  static const String pairingQrValidate = '/pairing/qr/validate';
  static const String pairingRevoke = '/pairing/revoke';
  static const String pairingActive = '/pairing/active';

  // ─── Devices ─────────────────────────────────────────────────────────
  static String deviceRegister(String childId) => '/devices/$childId/register';
  static String deviceList(String childId) => '/devices/$childId';
  static String deviceRename(String deviceId, String childId) =>
      '/devices/$deviceId/rename/$childId';
  static String deviceRemove(String deviceId, String childId) =>
      '/devices/$deviceId/$childId';
  static String deviceForceLogout(String deviceId, String childId) =>
      '/devices/$deviceId/force-logout/$childId';

  // ─── Permissions ─────────────────────────────────────────────────────
  static const String permissionsAll = '/permissions/children';
  static String permissionsChild(String childId) =>
      '/permissions/children/$childId';

  // ─── Notifications ───────────────────────────────────────────────────
  static const String notificationsRegister = '/users/me/notification-token';
  // DELETE counterpart used on logout to remove this device's token.
  static const String notificationUnregister = '/users/me/notification-token';
  static const String notificationsPreferences = '/notifications/preferences';
  static String notificationsPreferencesChild(String childId) =>
      '/notifications/preferences/$childId';
  static const String notificationsInbox = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';

  // ─── Sync ────────────────────────────────────────────────────────────
  static String syncDomain(String domain) => '/sync/$domain';
  static const String syncFull = '/sync';

  // ─── Presence ────────────────────────────────────────────────────────
  static const String presenceHeartbeat = '/presence/heartbeat';
  static const String presenceDevices = '/presence/devices';

  // ─── Task Engine v2 ──────────────────────────────────────────────────
  static const String tasksV2 = '/tasks/v2';
  static const String tasksV2Stats = '/tasks/v2/stats';
  static const String tasksV2Archive = '/tasks/v2/archive-old';
  static const String tasksV2BulkAssign = '/tasks/v2/bulk-assign';
  static const String tasksV2Preview = '/tasks/v2/preview/reward';
  static const String taskTemplates = '/task-templates';

  static String taskV2ById(String taskId) => '/tasks/v2/$taskId';
  static String taskV2Complete(String taskId) => '/tasks/v2/$taskId/complete';
  static String taskV2Completions(String taskId) =>
      '/tasks/v2/$taskId/completions';
  static String taskV2Child(String childId) => '/tasks/v2/child/$childId';
  static String taskV2ApproveCompletion(String completionId) =>
      '/tasks/v2/completions/$completionId/approve';
  static String taskTemplateById(String templateId) =>
      '/task-templates/$templateId';
  static String taskTemplateCreate(String templateId) =>
      '/task-templates/$templateId/create-task';

  // ─── Wallet v2 ───────────────────────────────────────────────────────
  // Wallet v2 is administrative and childId-scoped on the backend.
  static const String walletV2 = '/wallet/v2';
  static String walletV2Balance(String childId) => '/wallet/v2/$childId';
  static String walletV2Transactions(String childId) =>
      '/wallet/v2/$childId/transactions';
  static String walletV2Summary(String childId) =>
      '/wallet/v2/$childId/summary';
  static String walletV2Credit(String childId) => '/wallet/v2/$childId/credit';
  static String walletV2Debit(String childId) => '/wallet/v2/$childId/debit';
  static String walletV2Adjust(String childId) => '/wallet/v2/$childId/adjust';

  // ─── Store v2 ────────────────────────────────────────────────────────
  static const String storeV2 = '/store/v2';
  static const String storeV2Items = '/store/v2/items';
  static const String storeV2Stats = '/store/v2/stats';
  static const String storeV2FamilyRedemptions = '/store/v2/family/redemptions';

  static String storeV2ById(String itemId) => '/store/v2/items/$itemId';
  static String storeV2Redeem(String itemId) =>
      '/store/v2/items/$itemId/redeem';
  static String storeV2ChildRedemptions(String childId) =>
      '/store/v2/child/$childId/redemptions';
  static String storeV2Approve(String redemptionId) =>
      '/store/v2/redemptions/$redemptionId/approve';
  static String storeV2Fulfill(String redemptionId) =>
      '/store/v2/redemptions/$redemptionId/fulfill';
  static String storeV2Cancel(String redemptionId) =>
      '/store/v2/redemptions/$redemptionId/cancel';

  // ─── Gamification v2 ─────────────────────────────────────────────────
  static const String gamificationV2Achievements =
      '/gamification/v2/achievements';
  static String gamificationV2AchievementsChild(String childId) =>
      '/gamification/v2/achievements/$childId';
  static String gamificationV2AchievementProgress(String childId) =>
      '/gamification/v2/achievements/$childId/progress';
  static String gamificationV2AchievementClaim(
    String childId,
    String achievementId,
  ) => '/gamification/v2/achievements/$childId/$achievementId/claim';
  static String gamificationV2AchievementUnclaimed(String childId) =>
      '/gamification/v2/achievements/$childId/unclaimed';
  static String gamificationV2AchievementCheck(String childId) =>
      '/gamification/v2/achievements/$childId/check';

  static String gamificationV2StreaksChild(String childId) =>
      '/gamification/v2/streaks/$childId';
  static String gamificationV2StreakStats(String childId) =>
      '/gamification/v2/streaks/$childId/stats';
  static String gamificationV2StreakIncrement(String childId) =>
      '/gamification/v2/streaks/$childId/increment';
  static String gamificationV2StreakHistory(String childId) =>
      '/gamification/v2/streaks/$childId/history';

  static String gamificationV2AnalyticsSnapshot(String childId) =>
      '/gamification/v2/analytics/snapshot/$childId';
  static String gamificationV2AnalyticsChild(String childId) =>
      '/gamification/v2/analytics/child/$childId';
  static const String gamificationV2AnalyticsFamily =
      '/gamification/v2/analytics/family';
  static String gamificationV2AnalyticsHabits(String childId) =>
      '/gamification/v2/analytics/habits/$childId';

  // ─── Pets ────────────────────────────────────────────────────────────
  static const String pets = '/pets';
  static const String petsTypes = '/pets/types';
  static const String petsStats = '/pets/stats';
  static String petsById(String petId) => '/pets/$petId';

  // ─── Virtual Home ───────────────────────────────────────────────────
  static const String virtualHome = '/virtual-home';
  static const String virtualHomeFurniture = '/virtual-home/furniture';
  static const String virtualHomeUnlockRoom = '/virtual-home/unlock-room';
  static const String virtualHomeStats = '/virtual-home/stats';

  // ─── Seasonal Events ────────────────────────────────────────────────
  static const String eventsActive = '/events/active';
  static const String eventsUpcoming = '/events/upcoming';
  static const String eventsParticipate = '/events/participate';
  static const String eventsCheckIn = '/events/check-in';
  static const String eventsClaimReward = '/events/claim-reward';
  static const String eventsMyParticipations = '/events/my-participations';

  // ─── World Map ──────────────────────────────────────────────────────
  static const String worldAreas = '/world/areas';
  static const String worldProgress = '/world/progress';
  static const String worldTravel = '/world/travel';
  static const String worldCollect = '/world/collect';
  static const String worldInteractNpc = '/world/interact-npc';
  static const String worldStats = '/world/stats';

  // ─── Daily Journey ──────────────────────────────────────────────────
  static const String dailyJourneyToday = '/daily-journey/today';
  static const String dailyJourneyClaimGift = '/daily-journey/claim-gift';
  static const String dailyJourneyMissionProgress =
      '/daily-journey/mission-progress';
  static const String dailyJourneyClaimMission = '/daily-journey/claim-mission';
  static const String dailyJourneyClaimChallenge =
      '/daily-journey/claim-challenge';
  static const String dailyJourneyShowSurprise = '/daily-journey/show-surprise';
  static const String dailyJourneyClaimSurprise =
      '/daily-journey/claim-surprise';
  static const String dailyJourneyHistory = '/daily-journey/history';
  static const String dailyJourneyStats = '/daily-journey/stats';

  // ─── Parent Controls ────────────────────────────────────────────────
  static const String parentControlsBase = '/parent-controls';
  static const String parentControlsPlayTime = '/parent-controls/play-time';

  // ─── School Structure ──────────────────────────────────────────────
  static const String schoolBase = '/school';
  static String schoolById(String schoolId) => '/school/$schoolId';
  static String schoolGrades(String schoolId) => '/school/$schoolId/grades';
  static String schoolSubjects(String schoolId) => '/school/$schoolId/subjects';
  static const String schoolMyClasses = '/school/my-classes';
  static String schoolClassStudents(String classId) =>
      '/school/classes/$classId/students';
  static String schoolStats(String schoolId) => '/school/$schoolId/stats';

  // ─── Assignments ───────────────────────────────────────────────────
  static const String assignmentsBase = '/assignments';
  static const String assignmentsTeacher = '/assignments/teacher';
  static String assignmentsClass(String classId) =>
      '/assignments/class/$classId';
  static String assignmentById(String assignmentId) =>
      '/assignments/$assignmentId';
  static String assignmentSubmit(String assignmentId) =>
      '/assignments/$assignmentId/submit';
  static String assignmentGrade(String assignmentId, String studentId) =>
      '/assignments/$assignmentId/grade/$studentId';
  static String assignmentStats(String classId) =>
      '/assignments/class/$classId/stats';

  // ─── Attendance ────────────────────────────────────────────────────
  static const String attendanceBase = '/attendance';
  static const String attendanceFinalize = '/attendance/finalize';
  static String attendanceStats(String classId) => '/attendance/stats/$classId';
  static String attendanceStudent(String studentId) =>
      '/attendance/student/$studentId';
  static String attendanceStudentHistory(String studentId) =>
      '/attendance/student/$studentId/history';

  // ─── Announcements ─────────────────────────────────────────────────
  static const String announcementsBase = '/announcements';
  static const String announcementsTeacher = '/announcements/teacher';
  static const String announcementsStudent = '/announcements/student';
  static const String announcementsParent = '/announcements/parent';
  static String announcementAcknowledge(String id) =>
      '/announcements/$id/acknowledge';

  // ─── Messages ──────────────────────────────────────────────────────
  static const String messagesBase = '/messages';
  static const String messagesConversations = '/messages/conversations';
  static const String messagesUnread = '/messages/unread';
  static String messagesConversation(String userId) => '/messages/$userId';
  static String messagesRead(String userId) => '/messages/read/$userId';

  // ─── School Rewards ────────────────────────────────────────────────
  static const String schoolRewardsBase = '/school-rewards';
  static const String schoolRewardsStars = '/school-rewards/stars';
  static const String schoolRewardsCertificates =
      '/school-rewards/certificates';
  static const String schoolRewardsBadges = '/school-rewards/badges';
  static const String schoolRewardsRecognition = '/school-rewards/recognition';
  static const String schoolRewardsParticipation =
      '/school-rewards/participation';
  static String schoolRewardApprove(String rewardId) =>
      '/school-rewards/$rewardId/approve';
  static String schoolRewardStats(String schoolId) =>
      '/school-rewards/school/$schoolId/stats';

  // ─── Teacher Analytics ─────────────────────────────────────────────
  static const String teacherAnalyticsDashboard =
      '/teacher-analytics/dashboard';
  static String teacherAnalyticsClass(String classId) =>
      '/teacher-analytics/class/$classId';
  static String teacherAnalyticsStudent(String studentId) =>
      '/teacher-analytics/student/$studentId';
  static String teacherAnalyticsHomeworkRate(String classId) =>
      '/teacher-analytics/class/$classId/homework-rate';

  // ─── Intelligence ──────────────────────────────────────────────────
  static const String intelligenceEvents = '/intelligence/events';
  static const String intelligenceEventCounts = '/intelligence/events/counts';
  static const String intelligenceTimeline = '/intelligence/events/timeline';
  static String intelligenceGrowth(String userId) =>
      '/intelligence/growth/$userId';
  static const String intelligenceGrowthTimeline =
      '/intelligence/growth/timeline';
  static String intelligenceDimensionTrend(String dimension) =>
      '/intelligence/growth/dimension/$dimension';
  static const String intelligenceHabits = '/intelligence/habits';
  static String intelligenceHabitTrends(String habitType) =>
      '/intelligence/habits/$habitType/trends';
  static const String intelligenceEmergingHabits =
      '/intelligence/habits/emerging';
  static const String intelligenceDecliningHabits =
      '/intelligence/habits/declining';
  static const String intelligenceInsights = '/intelligence/insights';
  static String intelligenceAcknowledgeInsight(String id) =>
      '/intelligence/insights/$id/acknowledge';
  static const String intelligenceEvaluateRules =
      '/intelligence/insights/evaluate';
  static const String intelligenceTaskTrend = '/intelligence/trends/tasks';
  static const String intelligenceHomeworkTrend =
      '/intelligence/trends/homework';
  static const String intelligenceAttendanceTrend =
      '/intelligence/trends/attendance';
  static const String intelligenceReadingTrend = '/intelligence/trends/reading';
  static String intelligenceParentReport(String userId) =>
      '/intelligence/reports/parent-weekly/$userId';
  static const String intelligenceReports = '/intelligence/reports';
  static String intelligenceReport(String id) => '/intelligence/reports/$id';
  static const String intelligenceDailySummaries =
      '/intelligence/summaries/daily';
  static const String intelligenceWeeklySummaries =
      '/intelligence/summaries/weekly';
  static const String intelligenceMonthlySummaries =
      '/intelligence/summaries/monthly';

  // ─── Phase 8: Remote Config ────────────────────────────────────────
  static const String remoteConfig = '/remote-config';
  static const String remoteConfigClient = '/remote-config/client';
  static String remoteConfigByKey(String key) => '/remote-config/$key';
  static String remoteConfigChangelog(String key) =>
      '/remote-config/$key/changelog';

  // ─── Phase 8: CMS ─────────────────────────────────────────────────
  static String cmsByType(String type) => '/cms/$type';
  static String cmsById(String id) => '/cms/item/$id';
  static String cmsPublish(String id) => '/cms/$id/publish';
  static String cmsArchive(String id) => '/cms/$id/archive';
  static String cmsRevert(String id) => '/cms/$id/revert';
  static const String cmsSearch = '/cms/search';

  // ─── Phase 8: Event Config ────────────────────────────────────────
  static const String eventConfig = '/event-config';
  static const String eventConfigActive = '/event-config/active';
  static const String eventConfigUpcoming = '/event-config/upcoming';
  static String eventConfigById(String id) => '/event-config/$id';
  static String eventConfigActivate(String id) => '/event-config/$id/activate';
  static String eventConfigEnd(String id) => '/event-config/$id/end';
  static String eventConfigArchive(String id) => '/event-config/$id/archive';

  // ─── Phase 8: Reward Config ───────────────────────────────────────
  static const String rewardConfig = '/reward-config';
  static const String rewardConfigActive = '/reward-config/active';
  static String rewardConfigByKey(String key) => '/reward-config/$key';
  static String rewardConfigToggle(String key) => '/reward-config/$key/toggle';
  static String rewardConfigCalculate(String key) =>
      '/reward-config/$key/calculate';

  // ─── Phase 8: Feature Flags ───────────────────────────────────────
  static const String featureFlags = '/feature-flags';
  static const String featureFlagsClient = '/feature-flags/client';
  static String featureFlagByKey(String key) => '/feature-flags/$key';
  static String featureFlagToggle(String key) => '/feature-flags/$key/toggle';
  static String featureFlagRollout(String key) => '/feature-flags/$key/rollout';
  static String featureFlagChangelog(String key) =>
      '/feature-flags/$key/changelog';

  // ─── Phase 8: Announcements CMS ───────────────────────────────────
  static const String announcementsCms = '/announcements-cms';
  static const String announcementsCmsActive = '/announcements-cms/active';
  static const String announcementsCmsScheduled =
      '/announcements-cms/publish-scheduled';
  static String announcementsCmsById(String id) => '/announcements-cms/$id';
  static String announcementsCmsPublish(String id) =>
      '/announcements-cms/$id/publish';
  static String announcementsCmsSchedule(String id) =>
      '/announcements-cms/$id/schedule';
  static String announcementsCmsAcknowledge(String id) =>
      '/announcements-cms/$id/acknowledge';

  // ─── Phase 8: Experiments ─────────────────────────────────────────
  static const String experiments = '/experiments';
  static String experimentById(String id) => '/experiments/$id';
  static String experimentStart(String id) => '/experiments/$id/start';
  static String experimentPause(String id) => '/experiments/$id/pause';
  static String experimentComplete(String id) => '/experiments/$id/complete';
  static String experimentResults(String id) => '/experiments/$id/results';
  static String experimentAssign(String id) => '/experiments/$id/assign';

  // ─── Phase 8: Localization ────────────────────────────────────────
  static const String localization = '/localization';
  static String localizationByCode(String locale) =>
      '/localization/code/$locale';
  static String localizationById(String id) => '/localization/$id';
  static String localizationPublish(String id) => '/localization/$id/publish';
  static String localizationTranslations(String locale) =>
      '/localization/$locale/translations';
  static String localizationBulkTranslations(String locale) =>
      '/localization/$locale/translations/bulk';
  static String localizationStats(String locale) =>
      '/localization/$locale/stats';

  // ─── Phase 8: Accessibility ───────────────────────────────────────
  static String accessibilityPreset(String preset) =>
      '/accessibility/presets/$preset';
  static String accessibilityUser(String userId) =>
      '/accessibility/user/$userId';
  static String accessibilityUserPreset(String userId) =>
      '/accessibility/user/$userId/preset';
  static String accessibilitySchool(String schoolId) =>
      '/accessibility/school/$schoolId';
  static String accessibilityFamily(String familyId) =>
      '/accessibility/family/$familyId';
  static const String accessibilityBulkPreset = '/accessibility/bulk-preset';

  // ─── Phase 8: Analytics Ops ───────────────────────────────────────
  static const String analyticsOps = '/analytics-ops';
  static const String analyticsOpsDaily = '/analytics-ops/daily';
  static const String analyticsOpsWeekly = '/analytics-ops/weekly';
  static const String analyticsOpsMonthly = '/analytics-ops/monthly';
  static const String analyticsOpsTrend = '/analytics-ops/trend';
  static const String analyticsOpsDau = '/analytics-ops/dau-trend';
  static const String analyticsOpsRetention = '/analytics-ops/retention';
  static const String analyticsOpsAggregateWeek =
      '/analytics-ops/aggregate/week';
  static const String analyticsOpsAggregateMonth =
      '/analytics-ops/aggregate/month';

  // ─── Phase 8: Media ───────────────────────────────────────────────
  static const String media = '/media';
  static const String mediaPublic = '/media/public';
  static const String mediaSearch = '/media/search';
  static String mediaById(String id) => '/media/$id';
  static const String mediaSignedUrl = '/media/signed-url';
  static String mediaByTags(String tags) => '/media/tags/$tags';
  static String mediaByCategory(String category) => '/media/category/$category';
  static String mediaVersions(String id) => '/media/$id/versions';

  // ─── Phase 8: Content Versions ────────────────────────────────────
  static const String contentVersions = '/content-versions';
  static const String contentVersionsDrafts = '/content-versions/drafts';
  static const String contentVersionsReviews = '/content-versions/reviews';
  static String contentVersionsById(String contentId) =>
      '/content-versions/$contentId';
  static String contentVersionByNumber(String contentId, int version) =>
      '/content-versions/$contentId/$version';
  static String contentVersionReview(String contentId, int version) =>
      '/content-versions/$contentId/$version/review';
  static String contentVersionPublish(String contentId, int version) =>
      '/content-versions/$contentId/$version/publish';
  static String contentVersionRevert(String contentId, int version) =>
      '/content-versions/$contentId/$version/revert';
  static String contentVersionStats(String contentId) =>
      '/content-versions/$contentId/stats';

  // ─── Phase 8: Moderation ──────────────────────────────────────────
  static const String moderation = '/moderation';
  static const String moderationStats = '/moderation/stats';
  static const String moderationFlagged = '/moderation/flagged';
  static String moderationById(String id) => '/moderation/$id';
  static String moderationReview(String id) => '/moderation/$id/review';
  static String moderationResolve(String id) => '/moderation/$id/resolve';
  static String moderationEscalate(String id) => '/moderation/$id/escalate';
  static String moderationDismiss(String id) => '/moderation/$id/dismiss';
  static String moderationAudit(String id) => '/moderation/$id/audit';
  static String moderationByTarget(String targetType, String targetId) =>
      '/moderation/target/$targetType/$targetId';
}
