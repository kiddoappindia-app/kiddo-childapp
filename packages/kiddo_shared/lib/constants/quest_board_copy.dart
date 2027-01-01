/// Child-facing copy for the Quest Atlas dashboard and app shell.
///
/// Keep user-facing strings here instead of scattering literals through
/// widgets so the board can be localized or tone-tuned in one place.
class QuestBoardCopy {
  QuestBoardCopy._();

  // Shell
  static const String navBoard = 'Home';
  static const String navMe = 'Me';
  static const String school = 'School';
  static const String notifications = 'Notifications';
  static const String customizeAvatar = 'Customize avatar';

  // Home
  static const String homeNextQuest = 'Next quest';
  static const String homeTodayQuests = "Today's quests";
  static const String homeMoreRoutines = 'More routines';
  static String homeMoreRoutinesCount(int count) =>
      count == 1 ? '1 more quest' : '$count more quests';
  static String homeTodayProgress(int done, int total) =>
      '$done of $total done';
  static const String homeWaitingTitle = 'Waiting for a grown-up';
  static const String homeCompletedTitle = 'Completed';
  static const String homeAllClearTitle = 'All clear!';
  static const String homeAllClearBody =
      'No quests to do right now. Ask a grown-up for a new quest or play a game.';
  static const String homeTakePhoto = 'Take photo';
  static const String homeLetsGo = "Let's go!";
  static const String homeShowDone = 'Show completed';
  static const String homeHideDone = 'Hide completed';

  // Header
  static String greeting(String name) => 'Hey $name!';
  static const String greetingFallbackName = 'Explorer';

  // Day strip
  static const String thisWeek = 'This week';
  static const String startStreak = 'Start your streak';
  static String dayStreak(int days) => '$days-day streak';
  static const String fireLit = "Today's fire is lit. Keep it glowing.";
  static const String feedFlame = 'Finish one quest today to feed the flame.';
  static const String lightFlame = 'Light the fire with your first quest.';

  // Route
  static const String routeTitle = "Today's route";
  static const String routeEmpty = "No quests on today's route yet.";
  static const String routeEmptyNext =
      'Ask a grown-up to add your first quest, then check back.';
  static const String routeComplete =
      'Route complete. Every waypoint is cleared!';
  static String routeRemaining(int count) =>
      count == 1 ? '1 waypoint left.' : '$count waypoints left.';
  static const String routeRemainingHint = 'Start with the first active quest.';
  static const String routeOpenActive = 'Open active lane';
  static const String routeClearedLabel = 'cleared';
  static const String routeWaypoint = 'Waypoint';
  static String moreToday(int count) =>
      count == 1 ? '1 more quest today' : '$count more quests today';

  // Board
  static const String boardTitle = 'Quest Board';
  static const String boardSubtitle = 'Three lanes, one adventure.';
  static const String laneActive = 'Active';
  static const String laneReview = 'Review';
  static const String laneDone = 'Done';
  static const String laneActiveHint =
      'Pick a quest and start your next waypoint.';
  static const String laneReviewHint =
      'Finished quests wait here for a grown-up to check.';
  static const String laneDoneHint =
      'Approved quests and the points they earned.';
  static String openCount(int count) => count == 1 ? '1 open' : '$count open';
  static String laneSemantics(String lane, int count) =>
      count == 1 ? '$lane lane, 1 quest' : '$lane lane, $count quests';
  static String showingLatest(int shown, int total) =>
      'Showing the latest $shown of $total wins.';

  // Quest card
  static const String anytime = 'Anytime';
  static const String due = 'Due';
  static const String dueTomorrow = 'Due tomorrow';
  static const String wasDueYesterday = 'Was due yesterday';
  static const String overdue = 'Overdue';
  static const String statusActive = 'Active';
  static const String statusOverdue = 'Overdue';
  static const String statusNeedsChanges = 'Needs changes';
  static const String statusInReview = 'In review';
  static const String statusDone = 'Done';
  static const String photoProofNeeded = 'Photo needed';
  static const String proofAttached = 'Photo added';
  static const String completeQuest = "I did it!";
  static const String completingQuest = 'Sending…';
  static const String waitingForApproval = 'Waiting for a grown-up';
  static const String approved = 'Approved';
  static const String rejectedHint = 'Sent back — take another look.';
  static String pointsShort(int points) => '$points pts';
  static String earnPoints(int points) => 'Worth $points points';
  static String earnedPoints(int points) => '+$points points!';
  static String recurringLabel(String interval) {
    switch (interval.trim().toLowerCase()) {
      case 'daily':
      case 'day':
        return 'Every day';
      case 'weekly':
      case 'week':
        return 'Every week';
      case 'monthly':
      case 'month':
        return 'Every month';
      default:
        return 'Repeats';
    }
  }

  static String questSemantics(
    String title,
    String category,
    int points,
    String status,
  ) => '$title, $category, $points points, $status';
  static const String proofPreviewTitle = 'Proof photo';
  static const String proofUnavailable =
      "This photo couldn't be loaded — ask for a new one.";
  static const String close = 'Close';
  static const String photoRequired =
      'A proof photo is required. Your quest was not submitted.';
  static String photoCaptureFailed(String detail) =>
      'Could not attach a photo: $detail. Please try again.';

  // Dialogs and messages
  static const String finishTitle = 'Finish this quest?';
  static String finishBody(String title) =>
      'Mark "$title" as done? A grown-up will check your work.';
  static const String notYet = 'Not yet';
  static const String yesDone = "Yes, I'm done!";
  static const String questSubmitted = 'Quest submitted! Waiting for approval.';
  static const String questSubmittedTitle = 'Quest complete!';
  static const String questSubmittedBody =
      'Nice work! It is waiting for a grown-up to approve.';

  // Photo-first proof flow
  static const String photoSheetTitle = 'Add a photo';
  static const String photoSheetSubtitle = 'Show how you finished this quest!';
  static const String photoTakePhoto = 'Take a photo';
  static const String photoChooseLibrary = 'Choose from library';
  static const String photoPreviewTitle = 'Looks good?';
  static const String photoRetake = 'Retake';
  static const String photoUsePhoto = 'Use photo';
  static const String photoEmpty = 'That photo looks empty. Please try again.';
  static const String photoCameraFailed =
      'Could not open the camera. Try the library instead.';
  static const String photoLibraryFailed = 'Could not open the photo library.';

  // Me screen
  static const String meTitle = 'Me';
  static const String meCoins = 'Coins';
  static const String meStreak = 'Streak';
  static const String meBadges = 'Badges';
  static const String mePoints = 'Points';
  static const String meMyLook = 'My look';
  static const String meProgressSection = 'My progress';
  static const String meSettingsSection = 'Settings';
  static const String meAchievements = 'Achievements';
  static const String meChallenges = 'Challenges';
  static const String meWardrobe = 'My Wardrobe';
  static const String meAvatarStudio = 'Avatar Studio';
  static const String meAvatarLocked =
      'Ask a parent to enable avatar customization';
  static const String meWardrobeSubtitle = 'See the avatar items you own';
  static const String meAnimations = 'Animations';
  static const String meAnimationsSubtitle =
      'Screen motion, sounds and haptics';
  static const String meReportIssue = 'Report an issue';
  static const String meReportIssueSubtitle = 'Shake your phone or tap here';
  static const String meCheckUpdates = 'Check for updates';
  static const String meLogout = 'Log out';
  static const String meRankTitle = 'Explorer';
  static String completeFailed(String detail) =>
      'The quest was not submitted: $detail';
  static const String redeemTitle = 'Redeem this reward?';
  static String redeemBody(String title, int points) =>
      'Spend $points points on "$title"?';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static String redeemFailed(String detail) => 'Could not redeem: $detail';

  // Empty and error states
  static const String addFirstQuest = 'Add your first quest';
  static const String addFirstQuestBody =
      'Ask a grown-up to add one from the parent app. New quests land here automatically.';
  static const String refreshBoard = 'Refresh board';
  static const String noActiveQuests = 'No active quests';
  static const String noActiveQuestsBody =
      'The trail is clear. Ask a grown-up for a new quest or explore the games hub.';
  static const String browseGames = 'Browse games';
  static const String noReviewQuests = 'Nothing waiting';
  static const String noReviewQuestsBody =
      "Quests you finish will wait here for a grown-up's check.";
  static const String noDoneQuests = 'No wins yet';
  static const String noDoneQuestsBody =
      'Finish a quest and it will land here with its points.';
  static const String loadErrorTitle = "We couldn't load your quests";
  static const String loadErrorBody =
      'Check your connection, then try again. Your points and streak are safe.';
  static const String tryAgain = 'Try again';
  static const String loadErrorHint = 'Pull down to retry.';

  // Rewards
  static const String rewardShelf = 'Reward shelf';
  static String rewardItems(int count) =>
      count == 1 ? '1 reward' : '$count rewards';
  static const String noRewards = 'No rewards yet';
  static const String noRewardsBody =
      'Ask a grown-up to add a reward for your points.';
  static const String redeem = 'Redeem';
  static String needMorePoints(int points) => 'Need $points more';
  static String rewardSemantics(String title, int points) =>
      '$title, costs $points points';

  // Momentum
  static const String momentum = 'Your momentum';
  static const String level = 'Level';
  static const String xp = 'XP';
  static const String xpToNextLevel = 'XP to next level';
  static const String achievements = 'Achievements';
  static const String badges = 'Badges';
  static const String challenges = 'Challenges';
  static const String streakShortcut = 'Streaks';
  static const String progressUnavailable = "Couldn't load your progress";
  static const String eventBoost = 'Event boost';
  static String eventMultiplier(String label, double multiplier) =>
      '$label · ${multiplier}x points';

  // Locked screen
  static const String quietTitle = 'Quiet time';
  static const String quietBody =
      'The trail is resting for now. Come back after quiet hours to pick up your quests.';
  static const String logout = 'Log out';
  static const String loading = 'Charting your quest board…';
}
