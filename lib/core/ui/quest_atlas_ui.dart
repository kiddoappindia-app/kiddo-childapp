import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

/// Shared Quest Atlas building blocks for the child app's inner screens.
///
/// The dashboard has its own richer Quest Board widgets; these lighter pieces
/// keep store, achievements, games, school, and settings consistent without
/// forcing a full board layout onto every destination.
class QuestSurface extends StatelessWidget {
  const QuestSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KidTokens.space4),
    this.margin,
    this.color,
    this.borderColor,
    this.onTap,
    this.radius = KidTokens.radiusXl,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? KidTokens.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? KidTokens.border),
        boxShadow: KidTokens.shadowSm,
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

class QuestPageHeader extends StatelessWidget {
  const QuestPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null)
                Text(
                  eyebrow!.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: KidTokens.sky700,
                    letterSpacing:
                        KidTokens.fontSizeXs * KidTokens.trackingWide,
                  ),
                ),
              Text(
                title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: KidTokens.inkMuted,
                    height: KidTokens.lineHeightNormal,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: KidTokens.space3),
          trailing!,
        ],
      ],
    );
  }
}

class QuestSectionTitle extends StatelessWidget {
  const QuestSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: KidTokens.inkMuted,
                  ),
                ),
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: KidTokens.space2),
          trailing!,
        ],
      ],
    );
  }
}

class QuestBadge extends StatelessWidget {
  const QuestBadge({
    super.key,
    required this.label,
    this.icon,
    this.color = KidTokens.sky,
    this.background = KidTokens.surfaceSky,
    this.rotated = false,
  });

  final String label;
  final IconData? icon;
  final Color color;
  final Color background;
  final bool rotated;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space2,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(9),
          topRight: Radius.circular(3),
          bottomLeft: Radius.circular(3),
          bottomRight: Radius.circular(9),
        ),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
                letterSpacing: KidTokens.trackingNormal,
              ),
            ),
          ),
        ],
      ),
    );
    if (!rotated) return badge;
    return Transform.rotate(angle: -0.035, child: badge);
  }
}

class QuestProgressBar extends StatelessWidget {
  const QuestProgressBar({
    super.key,
    required this.value,
    this.color = KidTokens.sky,
    this.backgroundColor = KidTokens.cloud200,
    this.height = 8,
  });

  final double value;
  final Color color;
  final Color backgroundColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(KidTokens.radiusFull),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0).toDouble(),
        minHeight: height,
        backgroundColor: backgroundColor,
        color: color,
      ),
    );
  }
}

class QuestEmptyState extends StatelessWidget {
  const QuestEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.color = KidTokens.sky,
    this.background = KidTokens.surfaceSky,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return QuestSurface(
      padding: const EdgeInsets.all(KidTokens.space6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(KidTokens.radiusLg),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: KidTokens.space3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: KidTokens.space1),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: KidTokens.inkMuted,
              height: KidTokens.lineHeightNormal,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: KidTokens.space4),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class QuestErrorState extends StatelessWidget {
  const QuestErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = "We couldn't load this page",
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return QuestEmptyState(
      icon: Icons.cloud_off_rounded,
      title: title,
      message: message,
      actionLabel: 'Try again',
      onAction: onRetry,
      color: KidTokens.coral700,
      background: KidTokens.surfaceCoral,
    );
  }
}

class QuestLoading extends StatelessWidget {
  const QuestLoading({super.key, this.message = 'Loading…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: KidTokens.space3),
          Text(
            message,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: KidTokens.inkMuted),
          ),
        ],
      ),
    );
  }
}

class QuestStatTile extends StatelessWidget {
  const QuestStatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.color = KidTokens.sky700,
    this.background = KidTokens.surfaceSky,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return QuestSurface(
      padding: const EdgeInsets.symmetric(
        horizontal: KidTokens.space2,
        vertical: KidTokens.space3,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: KidTokens.space1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: KidTokens.inkMuted,
              letterSpacing: KidTokens.trackingNormal,
            ),
          ),
        ],
      ),
    );
  }
}
