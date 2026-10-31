import 'package:flutter/material.dart';

import 'package:kiddo_shared/dialogs/app_update_dialog.dart';
import 'package:kiddo_shared/services/app_update_service.dart';

/// Checks for a newer KidDo build once the first frame is on screen and, when
/// the device is not already running the newest release, offers the update.
///
/// Mounted once per app through `MaterialApp.builder`, which sits above the
/// `Navigator` — that is why the dialog routes are pushed through
/// [navigatorKey] instead of the usual `showDialog(context)`. The check is
/// throttled (see [AppUpdateService.checkInterval]) and never blocks startup.
class AppUpdateWatcher extends StatefulWidget {
  const AppUpdateWatcher({
    super.key,
    required this.appId,
    required this.navigatorKey,
    required this.child,
  });

  /// Manifest key for this app (`AppIdentifiers.child` / `AppIdentifiers.parent`).
  final String appId;

  /// The app's root navigator, used to show the update dialogs.
  final GlobalKey<NavigatorState> navigatorKey;

  final Widget child;

  @override
  State<AppUpdateWatcher> createState() => _AppUpdateWatcherState();
}

class _AppUpdateWatcherState extends State<AppUpdateWatcher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  Future<void> _checkForUpdate() async {
    final info = await AppUpdateService.check(appId: widget.appId);
    if (info == null || !info.isUpdateAvailable) return;

    if (!info.forceUpdate &&
        await AppUpdateService.isDismissed(widget.appId, info.release)) {
      return;
    }

    final navigator = widget.navigatorKey.currentState;
    if (navigator == null || !navigator.mounted) return;

    await showAppUpdateDialogOn(navigator, info: info);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
