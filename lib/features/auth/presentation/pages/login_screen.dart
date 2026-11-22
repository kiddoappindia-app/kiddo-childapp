import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/auth/presentation/pages/pin_login_screen.dart';
import 'package:kiddo_child/features/auth/presentation/widgets/quest_auth_widgets.dart';
import 'package:kiddo_shared/constants/app_identifiers.dart';
import 'package:kiddo_shared/dialogs/app_update_dialog.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/kiddo_auth_background.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _childCodeController = TextEditingController();
  bool _loading = false;
  bool _obscureCode = false;

  @override
  void dispose() {
    _childCodeController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final auth = context.read<AuthProvider>();
    setState(() => _loading = true);
    try {
      await auth.loginChildWithCode(_childCodeController.text);
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/child-dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KiddoAuthBackground(
      palette: KiddoAuthPalette.child,
      particleCount: 34,
      child: Theme(
        data: QuestAuthTheme.data(),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenH,
                  vertical: AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        _reveal(
                          const Center(child: QuestAuthLogo(size: 104)),
                          scale: true,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _reveal(
                          const Text(
                            'KidDo!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: KidTokens.fontDisplay,
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              height: 1,
                              color: QuestAuthColors.ink,
                            ),
                          ),
                          delay: 100.ms,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        _reveal(
                          const Text(
                            'Little tasks, big smiles.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: KidTokens.fontBody,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: QuestAuthColors.muted,
                            ),
                          ),
                          delay: 160.ms,
                        ),
                        const SizedBox(height: AppSpacing.xxxl),
                        _reveal(
                          Text(
                            'Ready for your\nnext quest?',
                            textAlign: TextAlign.center,
                            style: AppTypography.displayMedium.copyWith(
                              color: QuestAuthColors.ink,
                              fontSize: 32,
                              height: 1.08,
                              letterSpacing: -0.6,
                            ),
                          ),
                          delay: 240.ms,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _reveal(
                          const Text(
                            'Enter your secret access code below!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: KidTokens.fontBody,
                              fontSize: 15,
                              height: 1.4,
                              color: QuestAuthColors.muted,
                            ),
                          ),
                          delay: 300.ms,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        _reveal(
                          QuestAuthPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                QuestAuthTextField(
                                  controller: _childCodeController,
                                  hint: 'Enter your magic code',
                                  icon: Icons.vpn_key_rounded,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  obscureText: _obscureCode,
                                  suffixIcon: GestureDetector(
                                    onTap: () => setState(
                                      () => _obscureCode = !_obscureCode,
                                    ),
                                    child: Icon(
                                      _obscureCode
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: QuestAuthColors.muted,
                                      size: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                QuestAuthPrimaryButton(
                                  text: 'Start Adventure',
                                  icon: Icons.star_rounded,
                                  loading: _loading,
                                  onPressed: _loading ? null : _login,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                _orDivider(),
                                const SizedBox(height: AppSpacing.lg),
                                QuestAuthSecondaryButton(
                                  text: 'Use PIN',
                                  icon: Icons.pin_rounded,
                                  onPressed: _loading
                                      ? null
                                      : () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const PinLoginScreen(),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ),
                          delay: 360.ms,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _reveal(
                          Center(
                            child: TextButton.icon(
                              onPressed: _loading
                                  ? null
                                  : () => checkForAppUpdate(
                                      context,
                                      appId: AppIdentifiers.child,
                                    ),
                              icon: const Icon(
                                Icons.system_update_alt_rounded,
                                size: 15,
                              ),
                              label: const Text('Check for updates'),
                              style: TextButton.styleFrom(
                                foregroundColor: QuestAuthColors.muted,
                                textStyle: const TextStyle(
                                  fontFamily: KidTokens.fontBody,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          delay: 520.ms,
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
      ),
    );
  }

  Widget _orDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0x337E8DB8))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            'or',
            style: TextStyle(
              fontFamily: KidTokens.fontBody,
              color: QuestAuthColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Expanded(child: Divider(color: Color(0x337E8DB8))),
      ],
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
