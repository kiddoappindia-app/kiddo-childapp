import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/kiddo_auth_background.dart';

/// Colours pulled from the child app icon: midnight tile, electric cyan,
/// violet doorway, and the marigold star.
class QuestAuthColors {
  QuestAuthColors._();

  static const Color midnight = Color(0xFF050A24);
  static const Color midnightSoft = Color(0xFF0A1442);
  static const Color panel = Color(0xFF0B1338);
  static const Color field = Color(0xFF070E2A);
  static const Color cyan = Color(0xFF38D6FF);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color gold = Color(0xFFFFC83D);
  static const Color orange = Color(0xFFFF8A1F);
  static const Color ink = Color(0xFFF4F7FF);
  static const Color muted = Color(0xFF9FB0D8);
  static const Color mutedDeep = Color(0xFF7E8DB8);
  static const Color border = Color(0x3338D6FF);
  static const Color coralText = Color(0xFFFFC9C7);
}

class QuestAuthTheme {
  QuestAuthTheme._();

  static ThemeData data() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: KidTokens.fontBody,
      colorScheme: const ColorScheme.dark(
        primary: QuestAuthColors.gold,
        onPrimary: QuestAuthColors.midnight,
        secondary: QuestAuthColors.cyan,
        onSecondary: QuestAuthColors.midnight,
        surface: QuestAuthColors.panel,
        onSurface: QuestAuthColors.ink,
        error: KidTokens.coral,
        onError: QuestAuthColors.midnight,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: QuestAuthColors.gold,
        selectionColor: Color(0x5538D6FF),
        selectionHandleColor: QuestAuthColors.cyan,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: QuestAuthColors.panel,
        contentTextStyle: TextStyle(color: QuestAuthColors.ink),
      ),
    );
  }
}

/// The app icon treated as a floating tile on the night-sky auth backdrop.
class QuestAuthLogo extends StatelessWidget {
  const QuestAuthLogo({super.key, this.size = 104});

  final double size;

  @override
  Widget build(BuildContext context) {
    return KiddoAuthLogo(
      size: size,
      backgroundColor: const Color(0xFF0A1335),
      borderColor: const Color(0x4038D6FF),
      glowColor: const Color(0x6638D6FF),
      paddingFactor: 0.08,
    );
  }
}

/// A deep-navy glass panel that holds the sign-in controls.
class QuestAuthPanel extends StatelessWidget {
  const QuestAuthPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KidTokens.space5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xF20D1745), Color(0xF20A1030)],
        ),
        borderRadius: BorderRadius.circular(KidTokens.radius2xl),
        border: Border.all(color: QuestAuthColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 40,
            offset: Offset(0, 24),
          ),
          BoxShadow(color: Color(0x1438D6FF), blurRadius: 32, spreadRadius: 1),
        ],
      ),
      child: child,
    );
  }
}

class QuestAuthTextField extends StatefulWidget {
  const QuestAuthTextField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.center,
    this.letterSpacing = 2.2,
    this.keyboardType,
    this.suffixIcon,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final double letterSpacing;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;
  final ValueChanged<String>? onSubmitted;

  @override
  State<QuestAuthTextField> createState() => _QuestAuthTextFieldState();
}

class _QuestAuthTextFieldState extends State<QuestAuthTextField> {
  late final FocusNode _focusNode = FocusNode()..addListener(_onFocusChanged);

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    final radius = BorderRadius.circular(KidTokens.radiusLg);

    return AnimatedContainer(
      duration: KidTokens.durationFast,
      curve: KidTokens.ease,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: focused
            ? const [
                BoxShadow(
                  color: Color(0x5538D6FF),
                  blurRadius: 22,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        obscureText: widget.obscureText,
        textCapitalization: widget.textCapitalization,
        textAlign: widget.textAlign,
        keyboardType: widget.keyboardType,
        onSubmitted: widget.onSubmitted,
        cursorColor: QuestAuthColors.gold,
        style: TextStyle(
          color: QuestAuthColors.ink,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: widget.letterSpacing,
        ),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(
            color: QuestAuthColors.mutedDeep,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
          prefixIcon: Icon(
            widget.icon,
            color: focused ? QuestAuthColors.cyan : QuestAuthColors.muted,
            size: 20,
          ),
          suffixIcon: widget.suffixIcon,
          filled: true,
          fillColor: QuestAuthColors.field,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: KidTokens.space4,
            vertical: 17,
          ),
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: const BorderSide(color: QuestAuthColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: const BorderSide(color: QuestAuthColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: const BorderSide(
              color: QuestAuthColors.cyan,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// The single bright element on the screen: a marigold "start" action.
class QuestAuthPrimaryButton extends StatelessWidget {
  const QuestAuthPrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.loading = false,
    this.icon,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    return SizedBox(
      height: 54,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(KidTokens.radiusLg),
          child: Ink(
            decoration: BoxDecoration(
              gradient: disabled
                  ? const LinearGradient(
                      colors: [Color(0xFF2A335B), Color(0xFF222A4C)],
                    )
                  : const LinearGradient(
                      colors: [QuestAuthColors.gold, QuestAuthColors.orange],
                    ),
              borderRadius: BorderRadius.circular(KidTokens.radiusLg),
              boxShadow: disabled
                  ? const []
                  : const [
                      BoxShadow(
                        color: Color(0x55FFC83D),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: QuestAuthColors.midnight,
                    ),
                  )
                else if (icon != null) ...[
                  Icon(icon, size: 19, color: QuestAuthColors.midnight),
                  const SizedBox(width: KidTokens.space2),
                ],
                Text(
                  loading ? 'Opening the door…' : text,
                  style: TextStyle(
                    fontFamily: KidTokens.fontBody,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: disabled
                        ? QuestAuthColors.muted
                        : QuestAuthColors.midnight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class QuestAuthSecondaryButton extends StatelessWidget {
  const QuestAuthSecondaryButton({
    super.key,
    required this.text,
    required this.icon,
    this.onPressed,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(text),
        style: OutlinedButton.styleFrom(
          foregroundColor: QuestAuthColors.ink,
          backgroundColor: const Color(0x0D38D6FF),
          side: const BorderSide(color: Color(0x5538D6FF)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KidTokens.radiusLg),
          ),
          textStyle: const TextStyle(
            fontFamily: KidTokens.fontBody,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
