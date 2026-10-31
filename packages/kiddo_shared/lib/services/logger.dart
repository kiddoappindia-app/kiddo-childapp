import 'package:flutter/foundation.dart';

/// Centralized application logger.
/// Replace `print(...)` calls with [Logger.info], [Logger.warning] or [Logger.error].
///
/// Release builds never print: log lines can contain child identifiers and
/// API payload fragments that must not end up in device logs or log collectors.
class Logger {
  Logger._();

  static void info(String message) {
    if (kDebugMode) debugPrint('[KidDo] INFO: $message');
  }

  static void warning(String message) {
    if (kDebugMode) debugPrint('[KidDo] WARNING: $message');
  }

  static void error(String message) {
    if (kDebugMode) debugPrint('[KidDo] ERROR: $message');
  }

  static void debug(String message) {
    if (kDebugMode) debugPrint('[KidDo] DEBUG: $message');
  }
}