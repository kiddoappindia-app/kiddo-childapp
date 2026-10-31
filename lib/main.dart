import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:kiddo_child/app/bootstrap.dart';

void main() {
  // Surface uncaught startup/runtime errors instead of dying silently.
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        if (kDebugMode) {
          debugPrint('[Bootstrap] FlutterError: ${details.exceptionAsString()}');
        }
      };
      await bootstrapApp();
    },
    (error, stack) {
      if (kDebugMode) {
        debugPrint('[Bootstrap] Uncaught error: $error\n$stack');
      }
    },
  );
}
