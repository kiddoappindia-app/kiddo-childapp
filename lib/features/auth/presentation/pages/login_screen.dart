import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/auth/presentation/pages/pin_login_screen.dart';
import 'package:kiddo_shared/constants/app_identifiers.dart';
import 'package:kiddo_shared/dialogs/app_update_dialog.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/widgets/kiddo_auth_background.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';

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
      particleCount: 26,
      child: Theme(
        data: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: KidTokens.card.withValues(alpha: 0),
          colorScheme: const ColorScheme.light(
            primary: KidTokens.midnight,
            secondary: KidTokens.marigold,
            surface: KidTokens.card,
          ),
        ),
        child: Scaffold(
          backgroundColor: KidTokens.card.withValues(alpha: 0),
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
                      const SizedBox(height: AppSpacing.xxl),

                      // â”€â”€ Brand â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      Center(child: KiddoAuthLogo(size: 96))
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .scale(
                            begin: const Offset(0.88, 0.88),
                            end: const Offset(1, 1),
                            curve: Curves.easeOutBack,
                          ),
                      const SizedBox(height: AppSpacing.lg),
                      const Text(
                        'KidDo!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: KidTokens.midnight,
                        ),
                      ).animate().fadeIn(duration: 600.ms, delay: 120.ms),
                      const SizedBox(height: AppSpacing.xxs),
                      const Text(
                        'Little tasks, big smiles.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: KidTokens.inkMuted,
                        ),
                      ).animate().fadeIn(duration: 600.ms, delay: 200.ms),

                      const SizedBox(height: AppSpacing.xxxl),

                      // â”€â”€ Heading â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      Text(
                            'Ready for your\nnext quest?',
                            textAlign: TextAlign.center,
                            style: AppTypography.displayMedium,
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 260.ms)
                          .slideY(begin: 0.2),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                            'Enter your secret access code below!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: KidTokens.inkMuted,
                              height: 1.4,
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 340.ms)
                          .slideY(begin: 0.2),

                      const SizedBox(height: AppSpacing.xxl),

                      // â”€â”€ Form card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      ShadcnCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildTextField(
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
                                      color: KidTokens.inkMuted,
                                      size: 20,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: AppSpacing.xxl),

                                ShadcnButton(
                                  text: 'Start Adventure',
                                  onPressed: _loading ? null : _login,
                                  loading: _loading,
                                ),

                                const SizedBox(height: AppSpacing.md),

                                Row(
                                  children: [
                                    const Expanded(
                                      child: Divider(color: KidTokens.border),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                      ),
                                      child: Text(
                                        'or',
                                        style: TextStyle(
                                          color: KidTokens.inkMuted,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Expanded(
                                      child: Divider(color: KidTokens.border),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: AppSpacing.md),

                                ShadcnButton(
                                  text: 'Use PIN',
                                  variant: ShadcnButtonVariant.outline,
                                  leadingIcon: Icons.pin_rounded,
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
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 420.ms)
                          .slideY(begin: 0.12, curve: Curves.easeOutBack),

                      const SizedBox(height: AppSpacing.sm),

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
                            foregroundColor: KidTokens.inkMuted,
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ).animate().fadeIn(duration: 700.ms, delay: 600.ms),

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

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: KidTokens.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: KidTokens.border),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        textCapitalization: textCapitalization,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 16,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
          color: KidTokens.midnight,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: KidTokens.inkMuted,
            fontSize: 14,
            letterSpacing: 0,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Icon(icon, color: KidTokens.inkMuted, size: 20),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: const BorderSide(color: KidTokens.midnight, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}
