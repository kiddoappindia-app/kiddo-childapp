import 'package:flutter/material.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  static const List<String> _keys = [
    'taskAlerts',
    'rewardAlerts',
    'conversionAlerts',
    'purchaseAlerts',
    'giftAlerts',
    'campaignAlerts',
    'weeklySummary',
    'reminderNotifications',
    'quietHours',
    'whatsappSummary',
    'emailSummary',
  ];

  final Map<String, bool> _localPrefs = {
    'taskAlerts': true,
    'rewardAlerts': true,
    'conversionAlerts': true,
    'purchaseAlerts': true,
    'giftAlerts': true,
    'campaignAlerts': true,
    'weeklySummary': true,
    'reminderNotifications': true,
    'quietHours': false,
    'whatsappSummary': false,
    'emailSummary': false,
  };

  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await ApiService.get(
        Endpoints.managementNotificationsPreferences,
      );
      final data = ApiService.unwrap(response);
      final settings = data is Map ? data['settings'] : null;
      if (!mounted) return;
      if (settings is Map) {
        setState(() {
          for (final key in _keys) {
            final value = settings[key];
            if (value is bool) _localPrefs[key] = value;
          }
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load your saved preferences. Please try again.';
      });
    }
  }

  Future<void> _savePreference(String key, bool value) async {
    setState(() {
      _localPrefs[key] = value;
      _saving = true;
    });

    try {
      await ApiService.patch(
        Endpoints.managementNotificationsPreferences,
        body: {
          'preferences': {key: value},
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _localPrefs[key] = !value);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your preference. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        bottom: _saving
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: KidTokens.space6),
              children: [
                const Padding(
                  padding: EdgeInsets.all(KidTokens.space4),
                  child: QuestPageHeader(
                    eyebrow: 'Stay in the loop',
                    title: 'Notifications',
                    subtitle: 'Choose which updates reach you.',
                  ),
                ),
                if (_error != null)
                  MaterialBanner(
                    backgroundColor: KidTokens.surfaceCoral,
                    content: Text(
                      _error!,
                      style: const TextStyle(color: KidTokens.coral700),
                    ),
                    leading: const Icon(
                      Icons.cloud_off_rounded,
                      color: KidTokens.coral700,
                    ),
                    actions: [
                      TextButton(
                        onPressed: _loadPreferences,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                const _SectionHeader(title: 'Task & Reward Alerts'),
                _buildSwitch('Task Alerts', 'taskAlerts'),
                _buildSwitch('Reward Alerts', 'rewardAlerts'),
                _buildSwitch('Conversion Alerts', 'conversionAlerts'),
                _buildSwitch('Purchase Alerts', 'purchaseAlerts'),
                _buildSwitch('Gift Alerts', 'giftAlerts'),
                _buildSwitch('Campaign Alerts', 'campaignAlerts'),
                const _SectionHeader(title: 'Summary & Reminders'),
                _buildSwitch('Weekly Summary', 'weeklySummary'),
                _buildSwitch('Reminder Notifications', 'reminderNotifications'),
                _buildSwitch('Quiet Hours', 'quietHours'),
                _buildSwitch('WhatsApp Summary', 'whatsappSummary'),
                _buildSwitch('Email Summary', 'emailSummary'),
                const Padding(
                  padding: EdgeInsets.all(KidTokens.space4),
                  child: Text(
                    'Preferences are saved to your KidDo account. WhatsApp and '
                    'email summaries are only sent when your parent has added '
                    'contact details.',
                    style: TextStyle(
                      fontSize: KidTokens.fontSizeXs,
                      color: KidTokens.inkMuted,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSwitch(String label, String key) {
    return SwitchListTile(
      title: Text(label),
      value: _localPrefs[key] ?? false,
      onChanged: _saving ? null : (value) => _savePreference(key, value),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: KidTokens.midnight,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
