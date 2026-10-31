import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/widgets/kiddo_auth_background.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';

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
          appBarTheme: AppBarTheme(
            backgroundColor: KidTokens.card.withValues(alpha: 0),
            elevation: 0,
            foregroundColor: KidTokens.midnight,
          ),
        ),
        child: Scaffold(
          backgroundColor: KidTokens.card.withValues(alpha: 0),
          appBar: AppBar(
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
                      // â”€â”€ Brand â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      Center(child: KiddoAuthLogo(size: 78))
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .scale(
                            begin: const Offset(0.88, 0.88),
                            end: const Offset(1, 1),
                            curve: Curves.easeOutBack,
                          ),
                      const SizedBox(height: AppSpacing.lg),

                      // â”€â”€ Heading â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      Text(
                            'Enter your PIN',
                            textAlign: TextAlign.center,
                            style: AppTypography.displayMedium,
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 180.ms)
                          .slideY(begin: 0.2),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                            'Use your username or access code with your\n4 or 6 digit PIN.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: KidTokens.inkMuted,
                              height: 1.45,
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 260.ms)
                          .slideY(begin: 0.2),

                      const SizedBox(height: AppSpacing.xxl),

                      // â”€â”€ Form card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
                      ShadcnCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildField(
                                  controller: _identifierController,
                                  hint: 'Username or access code',
                                  icon: Icons.person_rounded,
                                  centered: false,
                                  onSubmitted: (_) =>
                                      _loading ? null : _login(),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                _buildField(
                                  controller: _pinController,
                                  hint: 'â€¢â€¢â€¢â€¢',
                                  icon: Icons.lock_rounded,
                                  centered: true,
                                  pin: true,
                                  onSubmitted: (_) =>
                                      _loading ? null : _login(),
                                  suffixIcon: GestureDetector(
                                    onTap: () => setState(
                                      () => _obscurePin = !_obscurePin,
                                    ),
                                    child: Icon(
                                      _obscurePin
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: KidTokens.inkMuted,
                                      size: 20,
                                    ),
                                  ),
                                ),

                                if (_error != null) ...[
                                  const SizedBox(height: AppSpacing.lg),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                      vertical: AppSpacing.sm,
                                    ),
                                    decoration: BoxDecoration(
                                      color: KidTokens.surfaceCoral,
                                      borderRadius: BorderRadius.circular(
                                        AppSpacing.radiusMd,
                                      ),
                                      border: Border.all(
                                        color: KidTokens.coral700.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          size: 18,
                                          color: KidTokens.coral700,
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Text(
                                            _error!,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: KidTokens.coral700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: AppSpacing.xxl),

                                ShadcnButton(
                                  text: 'Log In',
                                  onPressed: _loading ? null : _login,
                                  loading: _loading,
                                ),
                              ],
                            ),
                          )
                          .animate()
                          .fadeIn(duration: 700.ms, delay: 340.ms)
                          .slideY(begin: 0.12, curve: Curves.easeOutBack),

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

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool centered = false,
    bool pin = false,
    Widget? suffixIcon,
    ValueChanged<String>? onSubmitted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: KidTokens.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: KidTokens.border),
      ),
      child: TextField(
        controller: controller,
        obscureText: pin ? _obscurePin : false,
        keyboardType: pin ? TextInputType.number : TextInputType.text,
        autocorrect: false,
        textAlign: centered ? TextAlign.center : TextAlign.start,
        maxLength: pin ? 6 : null,
        style: pin
            ? const TextStyle(
                fontSize: 28,
                letterSpacing: 14,
                fontWeight: FontWeight.w800,
                color: KidTokens.midnight,
              )
            : const TextStyle(fontSize: 15, color: KidTokens.midnight),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontSize: pin ? 20 : 14,
            letterSpacing: pin ? 8 : 0,
            fontWeight: FontWeight.w400,
            color: KidTokens.inkMuted,
          ),
          counterText: '',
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
        onSubmitted: onSubmitted,
      ),
    );
  }
}
