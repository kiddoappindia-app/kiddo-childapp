import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_shared/config/app_config.dart';
import 'package:kiddo_shared/models/app_release.dart';

void main() {
  test('old manifest without channels parses top-level entries', () {
    final m = AppReleaseManifest.fromJson({
      'apps': {
        'child': {'version': '1.0.0', 'downloadUrl': 'https://x/normal.apk'},
      },
    }, channel: 'beta');
    expect(m.releaseFor('child')!.downloadUrl, 'https://x/normal.apk');
  });

  test('channel selects its own entry', () {
    final json = {
      'apps': {
        'child': {
          'label': 'Child App',
          'version': '2.0.0',
          'downloadUrl': 'https://x/normal.apk',
          'channels': {
            'beta': {'version': '2.0.0', 'downloadUrl': 'https://x/beta.apk'},
          },
        },
      },
    };
    expect(
      AppReleaseManifest.fromJson(json, channel: 'beta')
          .releaseFor('child')!
          .downloadUrl,
      'https://x/beta.apk',
    );
    expect(
      AppReleaseManifest.fromJson(json, channel: 'normal')
          .releaseFor('child')!
          .downloadUrl,
      'https://x/normal.apk',
    );
  });

  test('missing channel entry falls back to top-level', () {
    final json = {
      'apps': {
        'child': {
          'label': 'Child App',
          'version': '2.0.0',
          'downloadUrl': 'https://x/normal.apk',
        },
      },
    };
    final release =
        AppReleaseManifest.fromJson(json, channel: 'beta').releaseFor('child')!;
    expect(release.downloadUrl, 'https://x/normal.apk');
    expect(release.label, 'Child App');
  });

  test('channel sub-entry without label inherits parent label', () {
    final json = {
      'apps': {
        'child': {
          'label': 'Child App',
          'version': '2.0.0',
          'downloadUrl': 'https://x/normal.apk',
          'channels': {
            'beta': {'version': '2.0.0', 'downloadUrl': 'https://x/beta.apk'},
          },
        },
      },
    };
    final release =
        AppReleaseManifest.fromJson(json, channel: 'beta').releaseFor('child')!;
    expect(release.label, 'Child App');
  });

  test('same version and build across channels is not an update', () {
    final release = AppRelease.fromJson('child', {
      'version': '2.0.0',
      'buildNumber': 5,
      'downloadUrl': 'u',
    });
    expect(release.isNewerThan(version: '2.0.0', buildNumber: 5), isFalse);
  });

  test('AppConfig.channel defaults to normal', () {
    expect(AppConfig.channel, 'normal');
  });
}
