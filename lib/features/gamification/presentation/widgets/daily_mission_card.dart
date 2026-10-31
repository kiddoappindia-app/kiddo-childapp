import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/kid_design_tokens.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/kid_card.dart';
import 'package:kiddo_shared/widgets/kid_progress.dart';

class DailyMissionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int xp;
  final int points;
  final double progress;
  final int completedCount;
  final int totalCount;

  const DailyMissionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.xp,
    required this.points,
    required this.progress,
    required this.completedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return KidCard(
      margin: EdgeInsets.only(bottom: KidDesignTokens.spaceMd(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(KidDesignTokens.spaceXs(context)),
                decoration: BoxDecoration(
                  color: KidTokens.marigold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(
                    KidDesignTokens.radiusSm(context),
                  ),
                ),
                child: const Icon(
                  Icons.today_rounded,
                  color: KidTokens.marigold,
                ),
              ),
              SizedBox(width: KidDesignTokens.spaceSm(context)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: KidTypography.heading3(
                        context,
                      ).copyWith(color: KidTokens.midnight),
                    ),
                    Text(
                      subtitle,
                      style: KidTypography.bodyMedium(
                        context,
                      ).copyWith(color: KidTokens.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: KidDesignTokens.spaceSm(context)),
          KidProgress(value: progress),
          SizedBox(height: KidDesignTokens.spaceXs(context)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedCount / $totalCount ${KidStrings.completedToday}',
                style: KidTypography.labelSmall(
                  context,
                ).copyWith(color: KidTokens.inkMuted),
              ),
              Row(
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: KidDesignTokens.iconSm(context),
                    color: KidTokens.marigold,
                  ),
                  Text(
                    '+$xp ${KidStrings.xp}',
                    style: KidTypography.labelSmall(context).copyWith(
                      color: KidTokens.sky,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
