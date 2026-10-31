import 'dart:io';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:kiddo_shared/models/app_release.dart';
import 'package:kiddo_shared/services/logger.dart';

/// Android can download the APK itself and hand it to the package installer.
bool get supportsInAppDownload =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Downloads [release] into the app's temp folder and opens the Android
/// installer. Falls back to the browser when anything along the way fails, so
/// a broken download can never trap the user on an old build.
Future<bool> downloadAndOpenRelease(
  AppRelease release, {
  void Function(double progress)? onProgress,
}) async {
  if (!supportsInAppDownload) {
    return _openInBrowser(release, onProgress: onProgress);
  }

  try {
    onProgress?.call(0);

    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}${Platform.pathSeparator}${release.fileName}');

    final client = http.Client();
    try {
      final response =
          await client.send(http.Request('GET', Uri.parse(release.downloadUrl)));
      if (response.statusCode != 200) {
        throw HttpException(
          'HTTP ${response.statusCode} while downloading ${release.downloadUrl}',
        );
      }

      final total = response.contentLength ?? release.sizeBytes;
      var received = 0;

      final sink = file.openWrite();
      await for (final chunk in response.stream) {
        received += chunk.length;
        sink.add(chunk);
        if (total > 0) {
          onProgress?.call((received / total).clamp(0, 1).toDouble());
        }
      }
      await sink.flush();
      await sink.close();
    } finally {
      client.close();
    }

    final result = await OpenFilex.open(
      file.path,
      type: 'application/vnd.android.package-archive',
    );
    if (result.type != ResultType.done) {
      throw StateError('Android installer did not open: ${result.message}');
    }

    onProgress?.call(1);
    return true;
  } catch (error) {
    Logger.error('In-app update failed, opening the download page instead: $error');
    return _openInBrowser(release, onProgress: onProgress);
  }
}

Future<bool> _openInBrowser(
  AppRelease release, {
  void Function(double progress)? onProgress,
}) async {
  onProgress?.call(0);

  final uri = Uri.tryParse(release.downloadUrl);
  if (uri == null) return false;

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  onProgress?.call(opened ? 1 : 0);
  return opened;
}
