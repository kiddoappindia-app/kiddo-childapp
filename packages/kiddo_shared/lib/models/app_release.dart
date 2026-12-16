/// A published KidDo build, as described by the release manifest the web app
/// serves at `/app-releases.json`.
class AppRelease {
  const AppRelease({
    required this.appId,
    required this.label,
    required this.version,
    required this.buildNumber,
    required this.buildDate,
    required this.sizeBytes,
    required this.downloadUrl,
    this.forceUpdate = false,
  });

  /// Manifest key: `child` or `parent` (see `AppIdentifiers`).
  final String appId;

  /// Display name, e.g. `Child App`.
  final String label;

  /// Marketing version from `pubspec.yaml`, e.g. `1.0.1`.
  final String version;

  /// Android version code / pubspec build number, e.g. `2`.
  final int buildNumber;

  /// ISO date (`2026-10-18`) of the packaged APK.
  final String buildDate;

  /// APK size in bytes (0 when unknown).
  final int sizeBytes;

  /// Absolute URL of the APK.
  final String downloadUrl;

  /// When true the update prompt cannot be dismissed.
  final bool forceUpdate;

  factory AppRelease.fromJson(String appId, Map<String, dynamic> json) {
    return AppRelease(
      appId: appId,
      label: json['label'] as String? ?? appId,
      version: json['version'] as String? ?? '0.0.0',
      buildNumber: _asInt(json['buildNumber']),
      buildDate: json['buildDate'] as String? ?? '',
      sizeBytes: _asInt(json['sizeBytes']),
      downloadUrl: json['downloadUrl'] as String? ?? '',
      forceUpdate: json['forceUpdate'] == true,
    );
  }

  /// `v1.0.1 (2)`.
  String get versionLabel =>
      buildNumber > 0 ? 'v$version ($buildNumber)' : 'v$version';

  /// `68.7 MB`, or an empty string when the size is unknown.
  String get sizeLabel => sizeBytes <= 0
      ? ''
      : '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  /// File name used when the APK is downloaded on device.
  String get fileName {
    final segments = Uri.tryParse(downloadUrl)?.pathSegments;
    final last = (segments == null || segments.isEmpty) ? '' : segments.last;
    return last.isNotEmpty ? last : 'kiddo-$appId-app.apk';
  }

  /// True when this release is newer than the given installed version/build.
  bool isNewerThan({required String version, required int buildNumber}) {
    final comparison = compareVersions(this.version, version);
    if (comparison != 0) return comparison > 0;
    return this.buildNumber > buildNumber;
  }

  /// Compares dotted version strings, so `1.2.10` sorts above `1.2.9`.
  static int compareVersions(String a, String b) {
    final left = a.split('.');
    final right = b.split('.');
    final length = left.length > right.length ? left.length : right.length;

    for (var i = 0; i < length; i++) {
      final l = i < left.length ? int.tryParse(left[i].trim()) ?? 0 : 0;
      final r = i < right.length ? int.tryParse(right[i].trim()) ?? 0 : 0;
      if (l != r) return l > r ? 1 : -1;
    }

    return 0;
  }

  @override
  String toString() => 'AppRelease($appId $versionLabel)';

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}') ?? 0;
  }
}

/// The parsed `/app-releases.json` document.
class AppReleaseManifest {
  const AppReleaseManifest({this.generatedAt, required this.releases});

  final String? generatedAt;
  final Map<String, AppRelease> releases;

  factory AppReleaseManifest.fromJson(
    Map<String, dynamic> json, {
    String? channel,
  }) {
    final apps = json['apps'];
    final releases = <String, AppRelease>{};

    if (apps is Map) {
      apps.forEach((key, value) {
        if (value is Map) {
          final entry = Map<String, dynamic>.from(value);
          final channels = entry['channels'];
          final channelEntry = channel == null || channels is! Map
              ? null
              : channels[channel];
          if (channelEntry is Map) {
            final sub = Map<String, dynamic>.from(channelEntry);
            sub['label'] ??= entry['label'];
            releases['$key'] = AppRelease.fromJson('$key', sub);
          } else {
            releases['$key'] = AppRelease.fromJson('$key', entry);
          }
        }
      });
    }

    return AppReleaseManifest(
      generatedAt: json['generatedAt'] as String?,
      releases: releases,
    );
  }

  /// The release published for [appId], or null when it is not listed.
  AppRelease? releaseFor(String appId) => releases[appId];
}
