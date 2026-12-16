import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kiddo_shared/config/app_config.dart';
import 'package:kiddo_shared/models/app_release.dart';
import 'package:kiddo_shared/services/app_update_installer.dart';
import 'package:kiddo_shared/services/logger.dart';

/// What the update check found for this install.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.release,
    required this.currentVersion,
    required this.currentBuildNumber,
    this.forceUpdate = false,
  });

  final AppRelease release;
  final String currentVersion;
  final int currentBuildNumber;

  /// When true the prompt cannot be dismissed.
  final bool forceUpdate;

  bool get isUpdateAvailable => release.isNewerThan(
        version: currentVersion,
        buildNumber: currentBuildNumber,
      );

  /// `v1.0.0 (1)` — the build the device is running right now.
  String get currentVersionLabel => 'v$currentVersion ($currentBuildNumber)';
}

/// Compares the installed build with the release manifest the web app publishes
/// at `<site>/app-releases.json`.
///
/// The check is deliberately fail-soft: offline devices, malformed manifests or
/// an app that is not listed all resolve to `null` and never block startup.
class AppUpdateService {
  AppUpdateService._();

  /// How often a launch is allowed to hit the manifest.
  static const Duration checkInterval = Duration(hours: 6);

  static const String _lastCheckKeyPrefix = 'app_update_last_check_';
  static const String _dismissedKeyPrefix = 'app_update_dismissed_';

  /// Returns the available release for [appId], or null when the app is up to
  /// date, the throttling window has not elapsed, or anything went wrong.
  static Future<AppUpdateInfo?> check({
    required String appId,
    bool force = false,
  }) async {
    if (!force && !await _isCheckDue(appId)) return null;

    try {
      final manifestUrl = AppConfig.appReleasesUrl;
      if (manifestUrl.isEmpty) return null;

      final response = await http
          .get(
            Uri.parse(manifestUrl),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        Logger.warning('Update check: manifest responded ${response.statusCode}');
        return null;
      }

      final manifest = AppReleaseManifest.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
        channel: AppConfig.channel,
      );
      final release = manifest.releaseFor(appId);
      if (release == null || release.downloadUrl.isEmpty) return null;

      final packageInfo = await PackageInfo.fromPlatform();
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      final info = AppUpdateInfo(
        release: release,
        currentVersion: packageInfo.version,
        currentBuildNumber: currentBuild,
        forceUpdate: release.forceUpdate,
      );

      Logger.info(
        'Update check: installed ${info.currentVersionLabel}, '
        'latest ${release.versionLabel} '
        '(update available: ${info.isUpdateAvailable})',
      );

      // Only successful lookups start the throttle window, so a device that was
      // offline simply retries on the next launch.
      await _markChecked(appId);
      return info;
    } catch (error) {
      Logger.warning('Update check skipped: $error');
      return null;
    }
  }

  /// Downloads the release and asks the platform to install it.
  static Future<bool> downloadAndInstall(
    AppRelease release, {
    void Function(double progress)? onProgress,
  }) {
    return downloadAndOpenRelease(release, onProgress: onProgress);
  }

  /// `v1.0.1 (2)` — the build installed on this device, without a network call.
  /// Used by the settings screens to show the current version.
  static Future<String> installedVersionLabel() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final build = int.tryParse(packageInfo.buildNumber) ?? 0;
    return build > 0
        ? 'v${packageInfo.version} ($build)'
        : 'v${packageInfo.version}';
  }

  /// True when the family already dismissed [release].
  static Future<bool> isDismissed(String appId, AppRelease release) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_dismissedKeyPrefix$appId') ==
        '${release.version}+${release.buildNumber}';
  }

  /// Remembers that [release] should not be offered again.
  static Future<void> dismiss(String appId, AppRelease release) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_dismissedKeyPrefix$appId',
      '${release.version}+${release.buildNumber}',
    );
  }

  /// Forgets a dismissal, e.g. after a manual "check for updates".
  static Future<void> clearDismissed(String appId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_dismissedKeyPrefix$appId');
  }

  static Future<bool> _isCheckDue(String appId) async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt('$_lastCheckKeyPrefix$appId');
    if (last == null) return true;

    final elapsed = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(last),
    );
    return elapsed.abs() >= checkInterval;
  }

  static Future<void> _markChecked(String appId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        '$_lastCheckKeyPrefix$appId',
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (error) {
      Logger.warning('Update check: could not store timestamp ($error)');
    }
  }
}
