import 'package:url_launcher/url_launcher.dart';

import 'package:kiddo_shared/models/app_release.dart';

/// Web / desktop builds cannot install packages themselves.
bool get supportsInAppDownload => false;

/// Opens the release download URL in the browser.
Future<bool> downloadAndOpenRelease(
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
