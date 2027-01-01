import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/gamification/presentation/controllers/gamification_provider.dart';
import 'package:kiddo_child/features/settings/presentation/widgets/child_profile_header.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/models/user.dart' as app_model;
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';
import 'package:kiddo_shared/dialogs/shadcn_dialog.dart';
import 'package:kiddo_shared/widgets/shadcn_app_bar.dart';
import 'package:kiddo_shared/dialogs/report_issue_dialog.dart';
import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/constants/app_identifiers.dart';
import 'package:kiddo_shared/dialogs/app_update_dialog.dart';
import 'package:kiddo_shared/services/app_update_service.dart';
import 'package:kiddo_shared/services/support_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isSaving = false;
  String _versionLabel = '';

  @override
  void initState() {
    super.initState();
    _loadVersionLabel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final gamification = context.read<GamificationProvider>();
      if (!gamification.initialized) gamification.initialize();
      final avatar = context.read<AvatarProvider>();
      if (!avatar.initialLoadDone && avatar.avatar == null) {
        avatar.loadInitialData();
      }
    });
  }

  /// Shows the real installed build (pubspec version + build number) instead of
  /// a hardcoded label, and feeds the "Check for Updates" row.
  Future<void> _loadVersionLabel() async {
    final label = await AppUpdateService.installedVersionLabel();
    if (mounted) setState(() => _versionLabel = label);
  }

  Future<void> _updateSettings(app_model.UserSettings newSettings) async {
    setState(() => _isSaving = true);
    try {
      await context.read<AuthProvider>().updateProfile(settings: newSettings);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings updated successfully!'),
            backgroundColor: KidTokens.leaf700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: KidTokens.coral700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isParent = auth.isParent;
    final s = user?.settings ?? app_model.UserSettings();

    if (!isParent) {
      return _buildChildMe(auth, user, s);
    }

    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: ShadcnAppBar(
        title: 'Settings',
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenH),
        children: [
          _buildProfileCard(user),
          const SizedBox(height: AppSpacing.xxxl),

          if (isParent) ...[
            _buildSection('Account', [
              _SettingsTile(
                icon: Icons.lock_reset_rounded,
                iconColor: KidTokens.midnight,
                title: 'Change Password',
                subtitle: 'Update your security credentials',
                onTap: () => _showChangePassword(),
              ),
              _SettingsTile(
                icon: Icons.language_rounded,
                iconColor: KidTokens.sky700,
                title: 'Language',
                subtitle: 'Current: ${s.language}',
                onTap: () => _showLanguageSelection(s),
              ),
            ]),
            const SizedBox(height: AppSpacing.xxxl),

            _buildSection('Parental Controls', [
              _SettingsTile(
                icon: Icons.timer_rounded,
                iconColor: KidTokens.marigold700,
                title: 'Usage & Screen Time',
                subtitle: 'Set quiet hours and app locks',
                onTap: () => _showUsageControls(s),
              ),
              _SettingsTile(
                icon: Icons.games_rounded,
                iconColor: KidTokens.marigold,
                title: 'Gamification',
                subtitle: 'Control animations, badges, and avatars',
                onTap: () => _showGamificationTuning(s),
              ),
              _SettingsTile(
                icon: Icons.notifications_active_rounded,
                iconColor: KidTokens.leaf700,
                title: 'Notifications',
                subtitle: 'Manage task alerts and summaries',
                onTap: () => _showNotificationSettings(s),
              ),
            ]),
            const SizedBox(height: AppSpacing.xxxl),

            _buildSection('Family & Security', [
              _SettingsTile(
                icon: Icons.security_rounded,
                iconColor: KidTokens.sky700,
                title: 'Privacy & Data',
                subtitle: 'Safety, policy, and data protection',
                onTap: () => _showPrivacySettings(),
              ),
            ]),
            const SizedBox(height: AppSpacing.xxxl),

            _buildSection('Support', [
              _SettingsTile(
                icon: Icons.help_center_rounded,
                iconColor: KidTokens.marigold,
                title: 'Help & Support',
                subtitle: 'How to get help from your parent',
                onTap: _showHelp,
              ),
              _SettingsTile(
                icon: Icons.email_rounded,
                iconColor: KidTokens.marigold,
                title: 'Email Support',
                subtitle: KidDoSupport.email,
                onTap: () async {
                  final opened = await KidDoSupport.openEmail();
                  if (!opened && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'No email app found. Write to kiddoappindia@gmail.com',
                        ),
                      ),
                    );
                  }
                },
              ),
              _SettingsTile(
                icon: Icons.sync_rounded,
                iconColor: KidTokens.leaf700,
                title: 'Backend Connection',
                subtitle: 'Check the live API and database status',
                onTap: () => _showSyncStatus(),
              ),
              _SettingsTile(
                icon: Icons.flag_rounded,
                iconColor: KidTokens.coral700,
                title: 'Report an Issue',
                subtitle: 'Shake your phone or tap here',
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const ReportIssueDialog(),
                ),
              ),
            ]),
          ],

          if (!isParent) ...[
            _buildSection('My Avatar', [
              _SettingsTile(
                icon: Icons.palette_rounded,
                iconColor: KidTokens.marigold,
                title: 'Avatar Studio',
                subtitle: s.avatarCustomization
                    ? 'Customize your look, outfits, and accessories'
                    : 'Ask a parent to enable avatar customization',
                onTap: s.avatarCustomization
                    ? () => Navigator.pushNamed(context, AppRoutes.avatarStudio)
                    : null,
              ),
              _SettingsTile(
                icon: Icons.checkroom_rounded,
                iconColor: KidTokens.midnight,
                title: 'My Wardrobe',
                subtitle: 'See the avatar items you own',
                onTap: () => Navigator.pushNamed(context, AppRoutes.inventory),
              ),
            ]),
            const SizedBox(height: AppSpacing.xxxl),
            _buildSection('Preferences', [
              _buildSwitchTile(
                icon: Icons.animation,
                iconColor: KidTokens.marigold,
                title: 'Animations',
                subtitle: 'Enable screen transitions',
                value: s.animationsEnabled,
                onChanged: (v) =>
                    _updateSettings(s.copyWith(animationsEnabled: v)),
              ),
            ]),
            const SizedBox(height: AppSpacing.xxxl),
            _buildSection('Support', [
              _SettingsTile(
                icon: Icons.flag_rounded,
                iconColor: KidTokens.coral700,
                title: 'Report an Issue',
                subtitle: 'Shake your phone or tap here',
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => const ReportIssueDialog(),
                ),
              ),
            ]),
          ],

          _buildSection('App', [
            _SettingsTile(
              icon: Icons.system_update_alt_rounded,
              iconColor: KidTokens.sky700,
              title: 'Check for Updates',
              subtitle: _versionLabel.isEmpty
                  ? 'See if a newer KidDo build is available'
                  : 'You are on $_versionLabel',
              onTap: () =>
                  checkForAppUpdate(context, appId: AppIdentifiers.child),
            ),
          ]),
          const SizedBox(height: AppSpacing.xxxl),
          SizedBox(
            width: double.infinity,
            child: ShadcnButton(
              text: 'Log Out',
              variant: ShadcnButtonVariant.destructive,
              leadingIcon: Icons.logout_rounded,
              onPressed: () => _confirmLogout(auth),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          Center(
            child: Text(
              _versionLabel.isEmpty
                  ? 'KidDo \u2022 Secure for Kids'
                  : 'KidDo $_versionLabel \u2022 Secure for Kids',
              style: TextStyle(
                fontSize: 12,
                color: KidTokens.inkMuted.withValues(alpha: 0.7),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildChildMe(
    AuthProvider auth,
    app_model.User? user,
    app_model.UserSettings s,
  ) {
    final gamification = context.watch<GamificationProvider>();
    final progress = gamification.progress;
    final avatar = context.watch<AvatarProvider>();
    final look = PlushLook.resolve(avatar.baseConfig, avatar.previewEquipped);
    final coins = user?.points ?? 0;
    final streak =
        gamification.streakInfo?.currentStreak ??
        progress?.streak ??
        user?.streak ??
        0;

    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: ShadcnAppBar(
        title: QuestBoardCopy.meTitle,
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          KidTokens.space4,
          KidTokens.space2,
          KidTokens.space4,
          KidTokens.space24,
        ),
        children: [
          ChildProfileHeader(
            user: user,
            coins: coins,
            progress: progress,
            avatar: PlushAvatarView(
              look: look,
              size: 88,
              animate: s.animationsEnabled,
            ),
            onCustomize: s.avatarCustomization
                ? () => Navigator.pushNamed(context, AppRoutes.avatarStudio)
                : null,
            onBadges: () => Navigator.pushNamed(context, AppRoutes.badges),
          ),
          const SizedBox(height: KidTokens.space5),
          _buildMeSection(QuestBoardCopy.meMyLook, [
            _SettingsTile(
              icon: Icons.palette_rounded,
              iconColor: KidTokens.marigold700,
              title: QuestBoardCopy.meAvatarStudio,
              subtitle: s.avatarCustomization
                  ? 'Dress up your plush pal'
                  : QuestBoardCopy.meAvatarLocked,
              onTap: s.avatarCustomization
                  ? () => Navigator.pushNamed(context, AppRoutes.avatarStudio)
                  : null,
            ),
            _SettingsTile(
              icon: Icons.checkroom_rounded,
              iconColor: KidTokens.sky700,
              title: QuestBoardCopy.meWardrobe,
              subtitle: QuestBoardCopy.meWardrobeSubtitle,
              onTap: () => Navigator.pushNamed(context, AppRoutes.inventory),
            ),
          ]),
          const SizedBox(height: KidTokens.space5),
          _buildMeSection(QuestBoardCopy.meProgressSection, [
            _SettingsTile(
              icon: Icons.emoji_events_rounded,
              iconColor: KidTokens.marigold700,
              title: QuestBoardCopy.meAchievements,
              subtitle: '${gamification.unlockedAchievementCount} unlocked',
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.achievementsV2),
            ),
            _SettingsTile(
              icon: Icons.military_tech_rounded,
              iconColor: KidTokens.sky700,
              title: QuestBoardCopy.meBadges,
              subtitle: '${gamification.unlockedBadgeCount} unlocked',
              onTap: () => Navigator.pushNamed(context, AppRoutes.badges),
            ),
            _SettingsTile(
              icon: Icons.flag_rounded,
              iconColor: KidTokens.leaf700,
              title: QuestBoardCopy.meChallenges,
              subtitle: '${gamification.activeChallengeCount} active',
              onTap: () => Navigator.pushNamed(context, AppRoutes.challenges),
            ),
            _SettingsTile(
              icon: Icons.local_fire_department_rounded,
              iconColor: KidTokens.coral700,
              title: 'Streaks',
              subtitle: streak == 0 ? 'Start a streak' : '$streak-day streak',
              onTap: () => Navigator.pushNamed(context, AppRoutes.streaks),
            ),
          ]),
          const SizedBox(height: KidTokens.space5),
          _buildMeSection(QuestBoardCopy.meSettingsSection, [
            _buildSwitchTile(
              icon: Icons.animation_rounded,
              iconColor: KidTokens.marigold700,
              title: QuestBoardCopy.meAnimations,
              subtitle: QuestBoardCopy.meAnimationsSubtitle,
              value: s.animationsEnabled,
              onChanged: (v) =>
                  _updateSettings(s.copyWith(animationsEnabled: v)),
            ),
            _SettingsTile(
              icon: Icons.flag_rounded,
              iconColor: KidTokens.coral700,
              title: QuestBoardCopy.meReportIssue,
              subtitle: QuestBoardCopy.meReportIssueSubtitle,
              onTap: () => showDialog(
                context: context,
                builder: (_) => const ReportIssueDialog(),
              ),
            ),
            _SettingsTile(
              icon: Icons.system_update_alt_rounded,
              iconColor: KidTokens.sky700,
              title: QuestBoardCopy.meCheckUpdates,
              subtitle: _versionLabel.isEmpty
                  ? 'See if a newer KidDo build is available'
                  : 'You are on $_versionLabel',
              onTap: () =>
                  checkForAppUpdate(context, appId: AppIdentifiers.child),
            ),
          ]),
          const SizedBox(height: KidTokens.space5),
          SizedBox(
            width: double.infinity,
            child: ShadcnButton(
              text: QuestBoardCopy.meLogout,
              variant: ShadcnButtonVariant.destructive,
              leadingIcon: Icons.logout_rounded,
              onPressed: () => _confirmLogout(auth),
            ),
          ),
          const SizedBox(height: KidTokens.space5),
          Center(
            child: Text(
              _versionLabel.isEmpty
                  ? 'KidDo \u2022 Secure for Kids'
                  : 'KidDo $_versionLabel \u2022 Secure for Kids',
              style: TextStyle(
                fontSize: 12,
                color: KidTokens.inkMuted.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.md,
          ),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: KidTokens.midnight,
            ),
          ),
        ),
        ...tiles,
      ],
    );
  }

  Widget _buildProfileCard(app_model.User? user) {
    return ShadcnCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: KidTokens.surfaceSky,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Center(
              child: Text(
                (user?.firstName.isNotEmpty ?? false)
                    ? user!.firstName[0].toUpperCase()
                    : 'P',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: KidTokens.midnight,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${user?.firstName} ${user?.lastName ?? ''}'.trim(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: KidTokens.midnight,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  user?.email ?? user?.username ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: KidTokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.md,
          ),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: KidTokens.inkMuted,
              letterSpacing: 1,
            ),
          ),
        ),
        ...tiles,
      ],
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ShadcnCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: KidTokens.midnight,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: KidTokens.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePassword() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    bool obscureCurrent = true;
    bool obscureNew = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: KidTokens.card,
          surfaceTintColor: KidTokens.card.withValues(alpha: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            side: const BorderSide(color: KidTokens.border),
          ),
          title: const Text(
            'Change Password',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 18,
              color: KidTokens.midnight,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentController,
                obscureText: obscureCurrent,
                style: const TextStyle(color: KidTokens.midnight),
                decoration: InputDecoration(
                  labelText: 'Current Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureCurrent
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: KidTokens.inkMuted,
                    ),
                    onPressed: () =>
                        setDialogState(() => obscureCurrent = !obscureCurrent),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: newController,
                obscureText: obscureNew,
                style: const TextStyle(color: KidTokens.midnight),
                decoration: InputDecoration(
                  labelText: 'New Password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: KidTokens.inkMuted,
                    ),
                    onPressed: () =>
                        setDialogState(() => obscureNew = !obscureNew),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(color: KidTokens.inkMuted),
              ),
            ),
            ShadcnButton(
              text: 'Update',
              height: 40,
              onPressed: () async {
                if (currentController.text.isEmpty ||
                    newController.text.isEmpty) {
                  return;
                }
                Navigator.pop(context);
                setState(() => _isSaving = true);
                try {
                  await context.read<AuthProvider>().changePassword(
                    currentController.text,
                    newController.text,
                  );
                  if (mounted) {
                    _showSimpleDialog(
                      'Success',
                      'Password updated successfully!',
                    );
                  }
                } catch (e) {
                  if (mounted) _showSimpleDialog('Error', e.toString());
                } finally {
                  if (mounted) setState(() => _isSaving = false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelection(app_model.UserSettings s) {
    final languages = [
      'English (India)',
      'Hindi',
      'Marathi',
      'Gujarati',
      'Tamil',
    ];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: KidTokens.card,
        surfaceTintColor: KidTokens.card.withValues(alpha: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: const BorderSide(color: KidTokens.border),
        ),
        title: const Text(
          'Select Language',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: KidTokens.midnight,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: languages.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(
                languages[index],
                style: const TextStyle(color: KidTokens.midnight),
              ),
              trailing: s.language == languages[index]
                  ? const Icon(Icons.check_circle, color: KidTokens.midnight)
                  : null,
              onTap: () {
                Navigator.pop(context);
                _updateSettings(s.copyWith(language: languages[index]));
              },
            ),
          ),
        ),
      ),
    );
  }

  void _showUsageControls(app_model.UserSettings s) {
    ShadcnSheet.show(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Usage Controls',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: KidTokens.midnight,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Quiet Hours', style: TextStyle(fontSize: 14)),
            subtitle: const Text(
              'No app access after 9 PM',
              style: TextStyle(fontSize: 12, color: KidTokens.inkMuted),
            ),
            value: s.quietHours,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(quietHours: v));
            },
          ),
          const Divider(height: 1, color: KidTokens.border),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'App Access Lock',
              style: TextStyle(fontSize: 14),
            ),
            subtitle: const Text(
              'Lock the app immediately',
              style: TextStyle(fontSize: 12, color: KidTokens.inkMuted),
            ),
            value: s.lockAppAccess,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(lockAppAccess: v));
            },
          ),
        ],
      ),
    );
  }

  void _showGamificationTuning(app_model.UserSettings s) {
    ShadcnSheet.show(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gamification Tuning',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: KidTokens.midnight,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Animations', style: TextStyle(fontSize: 14)),
            value: s.animationsEnabled,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(animationsEnabled: v));
            },
          ),
          const Divider(height: 1, color: KidTokens.border),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Badge System', style: TextStyle(fontSize: 14)),
            value: s.badgesEnabled,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(badgesEnabled: v));
            },
          ),
          const Divider(height: 1, color: KidTokens.border),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Avatar Permissions',
              style: TextStyle(fontSize: 14),
            ),
            value: s.avatarCustomization,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(avatarCustomization: v));
            },
          ),
        ],
      ),
    );
  }

  void _showNotificationSettings(app_model.UserSettings s) {
    ShadcnSheet.show(
      context: context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notification Settings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: KidTokens.midnight,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Task Completion Alerts',
              style: TextStyle(fontSize: 14),
            ),
            value: s.taskAlerts,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(taskAlerts: v));
            },
          ),
          const Divider(height: 1, color: KidTokens.border),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Weekly Progress Summary',
              style: TextStyle(fontSize: 14),
            ),
            value: s.weeklySummary,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(weeklySummary: v));
            },
          ),
          const Divider(height: 1, color: KidTokens.border),
          const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              'COMMUNICATION CHANNELS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: KidTokens.inkMuted,
                letterSpacing: 1,
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'WhatsApp Summary',
              style: TextStyle(fontSize: 14),
            ),
            subtitle: const Text(
              'Get reports on WhatsApp',
              style: TextStyle(fontSize: 12, color: KidTokens.inkMuted),
            ),
            value: s.whatsappSummary,
            activeTrackColor: KidTokens.leaf.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(whatsappSummary: v));
            },
          ),
          const Divider(height: 1, color: KidTokens.border),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Email Summary', style: TextStyle(fontSize: 14)),
            subtitle: const Text(
              'Detailed PDF reports via email',
              style: TextStyle(fontSize: 12, color: KidTokens.inkMuted),
            ),
            value: s.emailSummary,
            activeTrackColor: KidTokens.midnight.withValues(alpha: 0.3),
            onChanged: (v) {
              Navigator.pop(context);
              _updateSettings(s.copyWith(emailSummary: v));
            },
          ),
        ],
      ),
    );
  }

  void _showPrivacySettings() {
    ShadcnDialog.show(
      context: context,
      title: 'Privacy & Security',
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'KidDo is committed to child safety. We never display ads and do not share child data with third parties.',
            style: TextStyle(color: KidTokens.inkMuted, fontSize: 14),
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            'All data is encrypted and accessible only by the registered parent account.',
            style: TextStyle(color: KidTokens.inkMuted, fontSize: 14),
          ),
        ],
      ),
      confirmText: 'OK',
    );
  }

  void _showHelp() {
    ShadcnDialog.show(
      context: context,
      title: 'Help & Support',
      content: const Text(
        'Need help? Ask your parent to check the KidDo Parent app, or use '
        '"Report an Issue" below to send the KidDo team a diagnostic report.\n\n'
        'For login problems, ask your parent for your access code or to reset '
        'your PIN.\n\nYou can also email kiddoappindia@gmail.com for help.',
        style: TextStyle(color: KidTokens.inkMuted, fontSize: 14),
      ),
      confirmText: 'Got it',
    );
  }

  Future<void> _showSyncStatus() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: KidTokens.card,
        surfaceTintColor: KidTokens.card.withValues(alpha: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: KidTokens.midnight,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            const Text(
              'Checking connection...',
              style: TextStyle(color: KidTokens.midnight),
            ),
          ],
        ),
      ),
    );

    try {
      // Real health probe: 200 + status "ok" means the API and database are up.
      final response = await ApiService.get(Endpoints.health);
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      final status = response is Map ? response['status'] : null;
      final database = response is Map ? response['database'] : null;
      final healthy = status == 'ok' && database == 'up';
      _showSimpleDialog(
        'Backend Connection',
        healthy
            ? 'All systems operational. API and database are connected.'
            : 'The backend responded, but it is not fully healthy '
                  '(status: ${status ?? 'unknown'}, database: ${database ?? 'unknown'}).',
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      _showSimpleDialog(
        'Backend Connection',
        'Could not reach the backend. Check your internet connection.\n\n$e',
      );
    }
  }

  /// Confirms before ending the session. The app-level auth session watcher
  /// moves the UI back to the login screen once the session is cleared.
  Future<void> _confirmLogout(AuthProvider auth) async {
    final confirmed = await ShadcnDialog.show<bool>(
      context: context,
      title: 'Log out of KidDo?',
      content: const Text(
        'You will need your access code (or PIN) to come back and play again.',
        style: TextStyle(color: KidTokens.inkMuted, fontSize: 14),
      ),
      confirmText: 'Log out',
      cancelText: 'Cancel',
    );

    if (confirmed == true) {
      await auth.logout();
    }
  }

  void _showSimpleDialog(String title, String message) {
    ShadcnDialog.show(
      context: context,
      title: title,
      content: Text(
        message,
        style: const TextStyle(color: KidTokens.inkMuted, fontSize: 14),
      ),
      confirmText: 'OK',
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ShadcnCard(
        padding: EdgeInsets.zero,
        child: Material(
          color: KidTokens.card.withValues(alpha: 0),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Icon(icon, size: 20, color: iconColor),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: KidTokens.midnight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: KidTokens.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: KidTokens.inkMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
