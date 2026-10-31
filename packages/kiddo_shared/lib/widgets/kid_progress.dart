import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/kid_design_tokens.dart';

class KidProgress extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;
  final bool showLabel;

  const KidProgress({
    super.key,
    required this.value,
    this.color,
    this.height = 12,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = KidDesignTokens.radiusSm(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showLabel)
              Padding(
                padding: EdgeInsets.only(
                  bottom: KidDesignTokens.spaceXxs(context),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${(animatedValue * 100).round()}%',
                      style: KidTypography.labelSmall(context).copyWith(
                        color: color ?? Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            LinearProgressIndicator(
              minHeight: height,
              value: animatedValue,
              backgroundColor: Colors.white.withValues(alpha: 0.15),
              color: color ?? const Color(0xFF4FC3F7),
              borderRadius: BorderRadius.circular(radius),
            ),
          ],
        ),
      ),
    );
  }
}

class KidStreakIndicator extends StatelessWidget {
  final int streak;
  final int maxStreak;
  final double size;

  const KidStreakIndicator({
    super.key,
    required this.streak,
    this.maxStreak = 7,
    this.size = 28,
  });

  @override
  Widget build(BuildContext context) {
    final radius = KidDesignTokens.radiusSm(context);
    final progress = (streak / maxStreak).clamp(0.0, 1.0);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_fire_department_rounded,
          color: streak > 0 ? const Color(0xFFFFB74D) : Colors.white38,
          size: KidDesignTokens.iconSm(context),
        ),
        SizedBox(width: KidDesignTokens.spaceXxs(context)),
        Text(
          '$streak',
          style: KidTypography.heading2(context).copyWith(
            color: streak > 0 ? const Color(0xFFFFB74D) : Colors.white54,
          ),
        ),
        SizedBox(width: KidDesignTokens.spaceXxs(context)),
        ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 600),
            builder: (context, val, _) => LinearProgressIndicator(
              minHeight: 6,
              value: val,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              color: streak > 0 ? const Color(0xFFFFB74D) : Colors.white38,
            ),
          ),
        ),
      ],
    );
  }
}
