import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/auth/presentation/widgets/quest_auth_widgets.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/kiddo_auth_background.dart';

class PinLoginScreen extends StatefulWidget {
  const PinLoginScreen({super.key});

  @override
  State<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  final _identifierController = TextEditingController();
  final _pinController = TextEditingController();
  bool _loading = false;
  bool _obscurePin = true;
  String? _error;
  int _attempts = 0;

  @override
  void dispose() {
    _identifierController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final identifier = _identifierController.text.trim();
    final pin = _pinController.text.trim();

    if (identifier.isEmpty) {
      setState(() => _error = 'Enter your username or access code');
      return;
    }
    if (pin.length != 4 && pin.length != 6) {
      setState(() => _error = 'PIN must be 4 or 6 digits');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await context.read<AuthProvider>().loginChildWithPin(identifier, pin);
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/child-dashboard');
      }
    } catch (e) {
      if (!mounted) return;
      _attempts++;
      setState(() {
        _error = 'Invalid details (${5 - _attempts} attempts remaining)';
        _pinController.clear();
      });

      if (_attempts >= 5) {
        setState(() => _error = 'Too many attempts. Please try again later.');
        Future.delayed(const Duration(minutes: 15), () {
          if (mounted) setState(() => _attempts = 0);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return KiddoAuthBackground(
      palette: KiddoAuthPalette.child,
      particleCount: 30,
      child: Theme(
        data: QuestAuthTheme.data(),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            foregroundColor: QuestAuthColors.ink,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
                vertical: AppSpacing.xl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _reveal(
                        const Center(child: QuestAuthLogo(size: 82)),
                        scale: true,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _reveal(
                        Text(
                          'Enter your PIN',
                          textAlign: TextAlign.center,
                          style: AppTypography.displayMedium.copyWith(
                            color: QuestAuthColors.ink,
                            fontSize: 32,
                            height: 1.08,
                            letterSpacing: -0.6,
                          ),
                        ),
                        delay: 120.ms,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _reveal(
                        const Text(
                          'Use your username or access code with your\n4 or 6 digit PIN.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: KidTokens.fontBody,
                            fontSize: 15,
                            height: 1.45,
                            color: QuestAuthColors.muted,
                          ),
                        ),
                        delay: 180.ms,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      _reveal(
                        QuestAuthPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              QuestAuthTextField(
                                controller: _identifierController,
                                hint: 'Username or access code',
                                icon: Icons.person_rounded,
                                textAlign: TextAlign.left,
                                letterSpacing: 0.2,
                                onSubmitted: (_) => _loading ? null : _login(),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              QuestAuthTextField(
                                controller: _pinController,
                                hint: '••••',
                                icon: Icons.lock_rounded,
                                keyboardType: TextInputType.number,
                                letterSpacing: 6,
                                obscureText: _obscurePin,
                                onSubmitted: (_) => _loading ? null : _login(),
                                suffixIcon: GestureDetector(
                                  onTap: () => setState(
                                    () => _obscurePin = !_obscurePin,
                                  ),
                                  child: Icon(
                                    _obscurePin
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: QuestAuthColors.muted,
                                    size: 20,
                                  ),
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: AppSpacing.lg),
                                _errorBanner(_error!),
                              ],
                              const SizedBox(height: AppSpacing.xxl),
                              QuestAuthPrimaryButton(
                                text: 'Log In',
                                icon: Icons.login_rounded,
                                loading: _loading,
                                onPressed: _loading ? null : _login,
                              ),
                            ],
                          ),
                        ),
                        delay: 240.ms,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: const Color(0x33EF6F6C),
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        border: Border.all(color: const Color(0x66EF6F6C)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: Color(0xFFFFB4B2),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: QuestAuthColors.coralText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reveal(
    Widget child, {
    Duration delay = Duration.zero,
    bool scale = false,
  }) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    var animated = child.animate().fadeIn(duration: 650.ms, delay: delay);
    if (scale) {
      animated = animated.scale(
        begin: const Offset(0.9, 0.9),
        end: const Offset(1, 1),
        curve: Curves.easeOutBack,
      );
    } else {
      animated = animated.slideY(begin: 0.12, curve: Curves.easeOutCubic);
    }
    return animated;
  }
}
