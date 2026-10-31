package dev.flutter.plugins.integration_test;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterPluginBinding;

/**
 * Release-only no-op stub for Flutter's dev-only integration_test plugin.
 *
 * The generated plugin registrant includes integration_test even in release,
 * but the real Android plugin is not packaged for release builds. This stub
 * satisfies the release compile and does nothing at runtime.
 */
public final class IntegrationTestPlugin implements FlutterPlugin {
  @Override
  public void onAttachedToEngine(FlutterPluginBinding binding) {
    // Integration tests never run in release.
  }

  @Override
  public void onDetachedFromEngine(FlutterPluginBinding binding) {
    // No-op.
  }
}
