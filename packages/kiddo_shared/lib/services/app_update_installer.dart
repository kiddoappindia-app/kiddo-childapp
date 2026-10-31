// Platform handoff for app updates.
//
// On Android the APK is downloaded next to the app's temp files and handed to
// the system package installer. Everywhere else — and whenever the in-app
// download fails — the download URL is opened in the browser so the platform
// can take over.
export 'app_update_installer_stub.dart'
    if (dart.library.io) 'app_update_installer_io.dart';
