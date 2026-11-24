import 'package:url_launcher/url_launcher.dart';

/// Central support contact for every KidDo app surface.
///
/// Keep this in sync with the web app's `supportEmail` constant.
class KidDoSupport {
  KidDoSupport._();

  static const String email = 'kiddoappindia@gmail.com';

  static Uri get emailUri => Uri(
    scheme: 'mailto',
    path: email,
    queryParameters: {'subject': 'KidDo Support'},
  );

  /// Opens the device mail app. Returns false when no handler is available.
  static Future<bool> openEmail() async {
    try {
      return await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
