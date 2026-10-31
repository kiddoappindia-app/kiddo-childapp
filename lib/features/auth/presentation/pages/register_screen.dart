import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/app_typography.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _familyNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    if (_passwordController.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 8 characters')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().register(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text.isEmpty
            ? null
            : _lastNameController.text,
        familyName: _familyNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Registration failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: KidTokens.background,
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
        backgroundColor: KidTokens.background,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create your family.',
                  style: AppTypography.displayMedium,
                ).animate().fadeIn(duration: 800.ms).slideX(begin: -0.1),

                const SizedBox(height: AppSpacing.xs),

                Text(
                      'Set up your parent account to start managing chores, rewards, and milestones.',
                      style: const TextStyle(
                        fontSize: 16,
                        color: KidTokens.inkMuted,
                        height: 1.4,
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 800.ms, delay: 200.ms)
                    .slideX(begin: -0.1),

                const SizedBox(height: AppSpacing.xxxl),

                ShadcnCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildTextField(
                                  controller: _firstNameController,
                                  hint: 'First Name *',
                                  icon: Icons.person_rounded,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: _buildTextField(
                                  controller: _lastNameController,
                                  hint: 'Last Name',
                                  icon: Icons.person_outline_rounded,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildTextField(
                            controller: _familyNameController,
                            hint: 'Family Name * (e.g., The Johnsons)',
                            icon: Icons.family_restroom_rounded,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildTextField(
                            controller: _emailController,
                            hint: 'Email *',
                            icon: Icons.email_rounded,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildTextField(
                            controller: _passwordController,
                            hint: 'Password *',
                            icon: Icons.lock_rounded,
                            isPassword: true,
                            obscureText: _obscurePassword,
                            onToggleVisibility: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildTextField(
                            controller: _confirmPasswordController,
                            hint: 'Confirm Password *',
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                            obscureText: _obscureConfirmPassword,
                            onToggleVisibility: () => setState(
                              () => _obscureConfirmPassword =
                                  !_obscureConfirmPassword,
                            ),
                          ),

                          const SizedBox(height: AppSpacing.xxxl),

                          SizedBox(
                            width: double.infinity,
                            child: ShadcnButton(
                              text: _loading
                                  ? 'Creating account...'
                                  : 'Create Family Account',
                              onPressed: _loading ? null : _register,
                              loading: _loading,
                            ),
                          ),
                        ],
                      ),
                    )
                    .animate()
                    .fadeIn(duration: 800.ms, delay: 400.ms)
                    .slideY(begin: 0.2, curve: Curves.easeOutBack),
              ],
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
    bool isPassword = false,
    bool obscureText = false,
    VoidCallback? onToggleVisibility,
    TextInputType? keyboardType,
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
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 15, color: KidTokens.midnight),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: KidTokens.inkMuted),
          prefixIcon: Icon(icon, color: KidTokens.inkMuted, size: 20),
          suffixIcon: isPassword
              ? GestureDetector(
                  onTap: onToggleVisibility,
                  child: Icon(
                    obscureText
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: KidTokens.inkMuted,
                    size: 20,
                  ),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            borderSide: const BorderSide(color: KidTokens.midnight, width: 1.5),
          ),
        ),
      ),
    );
  }
}
