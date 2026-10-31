import 'package:flutter/material.dart';

class KidDesignTokens {
  KidDesignTokens._();

  static const double _baseWidth = 375;

  static const fontDisplay = 'Outfit';
  static const fontBody = 'Quicksand';

  static double _scale(BuildContext c) {
    final w = MediaQuery.sizeOf(c).width;
    return (w / _baseWidth).clamp(0.75, 1.25);
  }

  // Border radius (responsive to screen size, not font scaling)
  static double radiusXxs(BuildContext c) => 4 * _scale(c);
  static double radiusSm(BuildContext c) => 8 * _scale(c);
  static double radiusMd(BuildContext c) => 12 * _scale(c);
  static double radiusLg(BuildContext c) => 16 * _scale(c);
  static double radiusXl(BuildContext c) => 20 * _scale(c);
  static double radiusFull(BuildContext c) => 999 * _scale(c);

  // Spacing system (4, 8, 12, 16, 20, 24, 32) scaled by screen width
  static double spaceXxs(BuildContext c) => 4 * _scale(c);
  static double spaceXs(BuildContext c) => 8 * _scale(c);
  static double spaceSm(BuildContext c) => 12 * _scale(c);
  static double spaceMd(BuildContext c) => 16 * _scale(c);
  static double spaceLg(BuildContext c) => 20 * _scale(c);
  static double spaceXl(BuildContext c) => 24 * _scale(c);
  static double spaceXxl(BuildContext c) => 32 * _scale(c);

  // Icon sizes (use textScaler for icon sizes since they relate to text)
  static double iconSm(BuildContext c) => MediaQuery.textScalerOf(c).scale(18);
  static double iconMd(BuildContext c) => MediaQuery.textScalerOf(c).scale(24);
  static double iconLg(BuildContext c) => MediaQuery.textScalerOf(c).scale(32);

  // Padding helpers
  static EdgeInsets padXs(BuildContext c) => EdgeInsets.all(spaceXs(c));
  static EdgeInsets padSm(BuildContext c) => EdgeInsets.all(spaceSm(c));
  static EdgeInsets padMd(BuildContext c) => EdgeInsets.all(spaceMd(c));
  static EdgeInsets padLg(BuildContext c) => EdgeInsets.all(spaceLg(c));
  static EdgeInsets hPadSm(BuildContext c) =>
      EdgeInsets.symmetric(horizontal: spaceSm(c));
  static EdgeInsets hPadMd(BuildContext c) =>
      EdgeInsets.symmetric(horizontal: spaceMd(c));

  // Button sizing
  static double buttonHeight(BuildContext c) => (48 * _scale(c)).clamp(44, 56);
  static double buttonMinWidth(BuildContext c) =>
      (64 * _scale(c)).clamp(48, 88);

  static bool isTablet(BuildContext c) =>
      MediaQuery.sizeOf(c).shortestSide > 600;
}

class KidTypography {
  // Heading
  static TextStyle displayLarge(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontDisplay,
    fontSize: MediaQuery.textScalerOf(c).scale(32),
    fontWeight: FontWeight.w900,
    letterSpacing: -1,
  );
  // Subtitle
  static TextStyle heading1(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontDisplay,
    fontSize: MediaQuery.textScalerOf(c).scale(24),
    fontWeight: FontWeight.w800,
  );
  // Body emphasis
  static TextStyle heading2(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontDisplay,
    fontSize: MediaQuery.textScalerOf(c).scale(18),
    fontWeight: FontWeight.w800,
  );
  // Body
  static TextStyle heading3(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontDisplay,
    fontSize: MediaQuery.textScalerOf(c).scale(15),
    fontWeight: FontWeight.w700,
  );
  // Caption
  static TextStyle bodyLarge(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontBody,
    fontSize: MediaQuery.textScalerOf(c).scale(15),
    fontWeight: FontWeight.w600,
  );
  // Button text / labels
  static TextStyle bodyMedium(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontBody,
    fontSize: MediaQuery.textScalerOf(c).scale(13),
    fontWeight: FontWeight.w500,
  );
  // Stat values
  static TextStyle labelLarge(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontDisplay,
    fontSize: MediaQuery.textScalerOf(c).scale(13),
    fontWeight: FontWeight.w800,
    letterSpacing: 0.3,
  );
  // Stat labels
  static TextStyle labelSmall(BuildContext c) => TextStyle(
    fontFamily: KidDesignTokens.fontBody,
    fontSize: MediaQuery.textScalerOf(c).scale(11),
    fontWeight: FontWeight.w700,
    letterSpacing: 0.3,
  );
}

class KidStrings {
  static const dashboardGreeting = 'Hey there, Explorer!';
  static const dashboardSubtitle = "Ready for today's adventure?";
  static const dailyMission = 'Daily Mission';
  static const completeTasks = 'Complete tasks to earn rewards!';
  static const myMissions = 'My Missions';
  static const rewardsShop = 'Rewards Shop';
  static const achievements = 'Achievements';
  static const streak = 'Day Streak';
  static const level = 'Level';
  static const points = 'Points';
  static const xp = 'XP';
  static const gems = 'Gems';
  static const missions = 'Missions';
  static const games = 'Games';
  static const shop = 'Shop';
  static const profile = 'Profile';
  static const doIt = 'DO IT!';
  static const waiting = 'Waiting...';
  static const buy = 'Redeem';
  static const cancel = 'Cancel';
  static const confirm = 'Confirm';
  static const missionComplete = 'Mission Complete?';
  static const missionCompleteMsg = 'Did you finish this task?';
  static const yesDone = 'YES!';
  static const notYet = 'Not Yet';
  static const rewardUnlocked = 'Reward Unlocked!';
  static const hooray = 'HOORAY!';
  static const quietTime = 'Quiet Time';
  static const quietTimeMsg = 'Time to rest and recharge.';
  static const logout = 'Log Out';
  static const allDone = 'All missions complete!';
  static const noTasks = 'No tasks yet.';
  static const pointsEarned = 'pts earned';
  static const dailyStreak = 'Daily Streak';
  static const completedToday = 'completed today';
  static const taskDifficulty = 'Difficulty';
  static const easy = 'Easy';
  static const medium = 'Medium';
  static const hard = 'Hard';
}
