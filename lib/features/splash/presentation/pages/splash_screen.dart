import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:kiddo_shared/services/notification_service.dart';
import 'package:kiddo_shared/services/push_notification_service.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/app/app_routes.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';

/// The intro video is 9:16 on taller phones. Matching the page to its warm
/// off-white edge lets the video stay uncropped while still reading as a
/// seamless full-screen splash.
const Color _splashBackground = Color(0xFFFCFBF8);

/// Full-screen animated brand splash.
///
/// Plays the bundled KidDo intro once, with its soundtrack, then hands off to
/// the login or dashboard route. The previous animated logo doubles as the
/// loading state and as a fallback when video cannot start (unsupported codec,
/// web autoplay policy, test environment), so startup never sticks on a blank
/// screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const String videoAsset = 'assets/animations/kiddo_splash.mp4';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// How long the animated fallback stays up when video cannot play.
  static const Duration _fallbackDuration = Duration(seconds: 3);

  /// Never hold startup longer than this for session restore.
  static const Duration _authTimeout = Duration(seconds: 5);

  /// First cold starts can be slow; give the native/Firebase boot a wide
  /// window to reach the Flutter splash before we show the static fallback.
  static const Duration _videoStartupTimeout = Duration(seconds: 25);

  /// Safety net in case playback stalls without reporting completion.
  static const Duration _maxSplashDuration = Duration(seconds: 40);

  VideoPlayerController? _video;
  Future<void>? _authReady;
  Timer? _fallbackTimer;
  Timer? _videoStartupTimer;
  Timer? _maxDurationTimer;
  bool _videoReady = false;
  bool _finishing = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _authReady = _waitForAuth();
    _videoStartupTimer = Timer(_videoStartupTimeout, _finish);
    _maxDurationTimer = Timer(_maxSplashDuration, _finish);
    unawaited(_startVideo());
  }

  Future<void> _startVideo() async {
    final controller = VideoPlayerController.asset(
      SplashScreen.videoAsset,
      // The intro soundtrack is part of the brand moment. Let it take audio
      // focus instead of mixing with music that may already be playing.
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: false),
    );
    _video = controller;

    try {
      await controller.initialize();
      if (!mounted) return;

      await controller.setVolume(1);
      await controller.setLooping(false);
      controller.addListener(_handleVideoValue);
      await controller.play();
      if (!mounted) return;

      // Playback is underway; the video now drives the transition.
      _videoStartupTimer?.cancel();
      setState(() => _videoReady = true);
    } catch (error) {
      if (mounted) {
        debugPrint('[Splash] Video unavailable, using fallback: $error');
        // Let the branded fallback breathe briefly, then continue startup.
        _videoStartupTimer?.cancel();
        _fallbackTimer = Timer(_fallbackDuration, _finish);
      }
    }
  }

  void _handleVideoValue() {
    final value = _video?.value;
    if (value == null) return;
    if (value.hasError || value.isCompleted) {
      _finish();
    }
  }

  Future<void> _waitForAuth() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final deadline = DateTime.now().add(_authTimeout);
    while (auth.loading && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    _fallbackTimer?.cancel();
    _videoStartupTimer?.cancel();
    _maxDurationTimer?.cancel();

    await _authReady;

    if (!mounted || _navigated) return;
    _navigated = true;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    Navigator.pushReplacementNamed(
      context,
      auth.isLoggedIn ? AppRoutes.childDashboard : AppRoutes.login,
    );

    // Permission prompts are intentionally kept off the splash: ask only
    // after the branded intro has handed off to the real first screen.
    unawaited(_initNotifications());
  }

  Future<void> _initNotifications() async {
    try {
      await PushNotificationService().initialize();
      await NotificationService.initialize();
    } catch (error) {
      debugPrint('[Splash] Notification init skipped: $error');
    }
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _videoStartupTimer?.cancel();
    _maxDurationTimer?.cancel();
    _video?.removeListener(_handleVideoValue);
    unawaited(_video?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    return Scaffold(
      backgroundColor: _splashBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const _FallbackSplash(),
          if (video != null && video.value.isInitialized)
            AnimatedOpacity(
              opacity: _videoReady ? 1 : 0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              child: SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: video.value.size.width,
                    height: video.value.size.height,
                    child: VideoPlayer(video),
                  ),
                ),
              ),
            ),
          if (_videoReady)
            Positioned(
              right: 20,
              bottom: 16,
              child: SafeArea(
                child: TextButton(
                  onPressed: _finish,
                  style: TextButton.styleFrom(
                    foregroundColor: KidTokens.inkMuted,
                    backgroundColor: KidTokens.white.withValues(alpha: 0.86),
                    side: const BorderSide(color: KidTokens.cloud300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontFamily: KidTokens.fontBody,
                      fontSize: KidTokens.fontSizeSm,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Skip'),
                ),
              ),
            ).animate().fadeIn(duration: 350.ms, delay: 700.ms),
        ],
      ),
    );
  }
}

/// Static brand reveal used while the video loads and whenever it cannot play.
class _FallbackSplash extends StatelessWidget {
  const _FallbackSplash();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _splashBackground,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Soft radial glow that fades in behind the mark.
                Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            KidTokens.marigold.withValues(alpha: 0.28),
                            KidTokens.marigold.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 650.ms, delay: 120.ms)
                    .scale(
                      begin: const Offset(0.6, 0.6),
                      end: const Offset(1, 1),
                      duration: 900.ms,
                      curve: Curves.easeOutCubic,
                    ),
                // Brand mark reveal: scale + fade followed by a light sweep.
                ClipRRect(
                      borderRadius: BorderRadius.circular(KidTokens.radius2xl),
                      child: Image.asset(
                        'assets/branding/app_icon.png',
                        width: 150,
                        height: 150,
                        filterQuality: FilterQuality.high,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 450.ms)
                    .scale(
                      begin: const Offset(0.72, 0.72),
                      end: const Offset(1, 1),
                      duration: 850.ms,
                      curve: Curves.easeOutBack,
                    )
                    .shimmer(
                      duration: 1200.ms,
                      delay: 650.ms,
                      color: KidTokens.white.withValues(alpha: 0.75),
                    ),
              ],
            ),
            const SizedBox(height: KidTokens.space6),
            const Text(
                  'KidDo!',
                  style: TextStyle(
                    fontFamily: KidTokens.fontDisplay,
                    fontSize: KidTokens.fontSize3xl,
                    fontWeight: FontWeight.w800,
                    letterSpacing:
                        KidTokens.fontSize3xl * KidTokens.trackingTight,
                    color: KidTokens.midnight,
                  ),
                )
                .animate()
                .fadeIn(duration: 500.ms, delay: 450.ms)
                .slideY(
                  begin: 0.35,
                  end: 0,
                  duration: 600.ms,
                  curve: Curves.easeOutCubic,
                ),
            const SizedBox(height: KidTokens.space2),
            Text(
              'Loading your adventure…',
              style: TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: KidTokens.fontSizeSm,
                fontWeight: FontWeight.w600,
                color: KidTokens.inkMuted,
              ),
            ).animate().fadeIn(duration: 500.ms, delay: 700.ms),
          ],
        ),
      ),
    );
  }
}
