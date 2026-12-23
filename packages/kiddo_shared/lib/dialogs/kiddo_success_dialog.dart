import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/services/current_user_service.dart';
import 'package:kiddo_shared/models/avatar.dart';
import 'package:kiddo_shared/widgets/kiddo_glass_card.dart';

class KidDoSuccessDialog extends StatelessWidget {
  final String title;
  final String message;
  final int? points;
  final int? level;
  final VoidCallback? onPrimaryAction;
  final String primaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final String? secondaryActionLabel;
  final bool isLoss;

  const KidDoSuccessDialog({
    super.key,
    required this.title,
    required this.message,
    this.points,
    this.level,
    this.onPrimaryAction,
    this.primaryActionLabel = 'AWESOME',
    this.onSecondaryAction,
    this.secondaryActionLabel,
    this.isLoss = false,
  });

  static void show(
    BuildContext context, {
    required String title,
    required String message,
    int? points,
    int? level,
    VoidCallback? onPrimaryAction,
    String primaryActionLabel = 'AWESOME',
    VoidCallback? onSecondaryAction,
    String? secondaryActionLabel,
    bool isLoss = false,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => KidDoSuccessDialog(
        title: title,
        message: message,
        points: points,
        level: level,
        onPrimaryAction: onPrimaryAction,
        primaryActionLabel: primaryActionLabel,
        onSecondaryAction: onSecondaryAction,
        secondaryActionLabel: secondaryActionLabel,
        isLoss: isLoss,
      ),
    );
  }

  static Widget dialog(
    BuildContext context, {
    required String title,
    required String message,
    int? points,
    int? level,
    String primaryActionLabel = 'AWESOME',
    String? secondaryActionLabel,
    bool isLoss = false,
  }) {
    return KidDoSuccessDialog(
      title: title,
      message: message,
      points: points,
      level: level,
      primaryActionLabel: primaryActionLabel,
      secondaryActionLabel: secondaryActionLabel,
      isLoss: isLoss,
      onPrimaryAction: () => Navigator.pop(context, true),
      onSecondaryAction: () => Navigator.pop(context, false),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Nullable lookup: the dialog is shown by apps that may not register a
    // CurrentUserService (this used to throw ProviderNotFoundException right
    // after a successful reward redemption). Falls back to the default avatar.
    final user = context.watch<CurrentUserService?>()?.user;
    final gender = user?.gender ?? 'male';
    final avatarId = gender == 'female' ? 'real-girl' : 'real-boy';

    final semanticParts = <String>[
      title,
      message,
      if (points != null && points! > 0) '+$points points',
      if (level != null && level! > 0) 'Level $level',
    ];

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticParts.join('. '),
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 60),
              child: KidDoGlassCard(
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
                color: const Color(0xFF1E293B),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isLoss ? const Color(0xFF94A3B8) : const Color(0xFFF3C44C),
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  if (points != null && points! > 0) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3C44C).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFF3C44C).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.stars_rounded, color: Color(0xFFF3C44C), size: 24),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '+$points POINTS',
                                style: const TextStyle(
                                  color: Color(0xFFF3C44C),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (level != null && level! > 0) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.military_tech_rounded,
                            color: Color(0xFFF3C44C),
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'LEVEL $level',
                                style: const TextStyle(
                                  color: Color(0xFFF3C44C),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      if (onSecondaryAction != null) ...[
                        Expanded(
                          child: TextButton(
                            onPressed: onSecondaryAction,
                            child: Text(
                              secondaryActionLabel?.toUpperCase() ?? 'CLOSE',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: ElevatedCompat(
                          onPressed: onPrimaryAction ?? () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isLoss ? const Color(0xFF64748B) : const Color(0xFFF3C44C),
                            foregroundColor: isLoss ? Colors.white : Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 0,
                          ),
                          child: Text(
                            primaryActionLabel.toUpperCase(),
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF1E293B),
                border: Border.all(
                  color: isLoss ? Colors.white24 : const Color(0xFFF3C44C).withValues(alpha: 0.3),
                  width: 4,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isLoss ? Colors.black26 : const Color(0xFFF3C44C).withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipOval(
                child: AnimatedAvatar(
                  avatarId: avatarId,
                  size: 100,
                ),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}
