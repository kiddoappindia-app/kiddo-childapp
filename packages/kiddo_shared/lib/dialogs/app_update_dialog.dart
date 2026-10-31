import 'dart:async';

import 'package:flutter/material.dart';

import 'package:kiddo_shared/models/app_release.dart';
import 'package:kiddo_shared/services/app_update_installer.dart';
import 'package:kiddo_shared/services/app_update_service.dart';

/// Offers the available release using [navigator] (the app's root navigator).
///
/// The update watcher is mounted above the `Navigator` inside
/// `MaterialApp.builder`, so it cannot rely on a `Navigator` ancestor the way
/// page code can — it pushes the dialog routes directly instead.
Future<void> showAppUpdateDialogOn(
  NavigatorState navigator, {
  required AppUpdateInfo info,
}) async {
  final accepted = await navigator.push<bool>(
    DialogRoute<bool>(
      context: navigator.context,
      barrierDismissible: !info.forceUpdate,
      builder: (_) => _AppUpdateDialog(info: info),
    ),
  );

  if (accepted == true) {
    if (!navigator.mounted) return;
    await installAppUpdateOn(navigator, info);
    return;
  }

  if (!info.forceUpdate) {
    await AppUpdateService.dismiss(info.release.appId, info.release);
  }
}

/// Manual entry point for a settings row ("Check for updates").
Future<void> checkForAppUpdate(
  BuildContext context, {
  required String appId,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.maybeOf(context);

  final info = await AppUpdateService.check(appId: appId, force: true);
  if (!navigator.mounted) return;

  if (info == null) {
    messenger?.showSnackBar(
      const SnackBar(content: Text('Could not check for updates right now.')),
    );
    return;
  }

  if (!info.isUpdateAvailable) {
    await AppUpdateService.clearDismissed(appId);
    messenger?.showSnackBar(
      SnackBar(
        content: Text('You are on the latest version (${info.currentVersionLabel}).'),
      ),
    );
    return;
  }

  await showAppUpdateDialogOn(navigator, info: info);
}

/// Downloads the release (Android) or opens it (other platforms) and lets the
/// platform take over the install.
Future<void> installAppUpdateOn(
  NavigatorState navigator,
  AppUpdateInfo info,
) async {
  final messenger = ScaffoldMessenger.maybeOf(navigator.context);

  // Platforms that cannot install packages themselves just get the download.
  if (!supportsInAppDownload) {
    final opened = await AppUpdateService.downloadAndInstall(info.release);
    if (opened) {
      messenger?.showSnackBar(
        const SnackBar(
          content: Text('Download started — open the file to finish installing.'),
        ),
      );
    }
    return;
  }

  final progress = ValueNotifier<double>(0);
  unawaited(
    navigator.push<void>(
      DialogRoute<void>(
        context: navigator.context,
        barrierDismissible: false,
        builder: (_) => _AppUpdateProgressDialog(
          release: info.release,
          progress: progress,
        ),
      ),
    ),
  );

  var started = false;
  try {
    started = await AppUpdateService.downloadAndInstall(
      info.release,
      onProgress: (value) => progress.value = value,
    );
  } finally {
    if (navigator.mounted && navigator.canPop()) {
      navigator.pop();
    }
  }
  // The notifier is intentionally left for the GC: the route may still be
  // animating out while it reads the last value.

  if (!started) {
    messenger?.showSnackBar(
      const SnackBar(
        content: Text('Could not start the update. Try again from the download page.'),
      ),
    );
  }
}

class _AppUpdateDialog extends StatelessWidget {
  const _AppUpdateDialog({required this.info});

  final AppUpdateInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final release = info.release;
    final size = release.sizeLabel;

    return Dialog(
      backgroundColor: theme.colorScheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
              ),
              child: Icon(
                Icons.system_update_alt_rounded,
                size: 32,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'A newer version is available',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Please update KidDo to keep things running smoothly. '
              '${release.versionLabel} is ready — you are on '
              '${info.currentVersionLabel}.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _DetailRow(label: 'Newest', value: release.versionLabel),
                  if (release.buildDate.isNotEmpty)
                    _DetailRow(label: 'Built', value: release.buildDate),
                  if (size.isNotEmpty) _DetailRow(label: 'Size', value: size),
                ],
              ),
            ),
            if (info.forceUpdate) ...[
              const SizedBox(height: 14),
              Text(
                'This update is required to keep using KidDo.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 22),
            Row(
              children: [
                if (!info.forceUpdate) ...[
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Later'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(
                      supportsInAppDownload ? 'Update now' : 'Download',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppUpdateProgressDialog extends StatelessWidget {
  const _AppUpdateProgressDialog({
    required this.release,
    required this.progress,
  });

  final AppRelease release;
  final ValueNotifier<double> progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: theme.colorScheme.surface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Downloading update',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'KidDo ${release.versionLabel}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (context, value, _) {
                  final percent = (value * 100).clamp(0, 100);
                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: value <= 0 ? null : value,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        value > 0 ? '${percent.toStringAsFixed(0)}%' : 'Starting…',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
