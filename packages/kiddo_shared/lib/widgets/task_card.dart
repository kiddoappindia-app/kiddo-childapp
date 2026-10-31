import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/kid_design_tokens.dart';
import 'package:kiddo_shared/widgets/kid_card.dart';

class TaskCard extends StatelessWidget {
  final String title;
  final String description;
  final String category;
  final int points;
  final int xp;
  final bool isCompleted;
  final bool isPending;
  final VoidCallback? onAction;
  final String actionLabel;

  const TaskCard({
    super.key,
    required this.title,
    required this.description,
    required this.category,
    required this.points,
    required this.xp,
    required this.isCompleted,
    required this.isPending,
    this.onAction,
    this.actionLabel = KidStrings.doIt,
  });

  @override
  Widget build(BuildContext context) {
    final categoryColor = _categoryColor(category);
    final categoryIcon = _categoryIcon(category);

    return KidCard(
      margin: EdgeInsets.only(bottom: KidDesignTokens.spaceSm(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(KidDesignTokens.spaceSm(context)),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(
                KidDesignTokens.radiusMd(context),
              ),
            ),
            child: Icon(
              categoryIcon,
              color: categoryColor,
              size: KidDesignTokens.iconMd(context),
            ),
          ),
          SizedBox(width: KidDesignTokens.spaceSm(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: KidDesignTokens.spaceXs(context),
                        vertical: KidDesignTokens.spaceXxs(context),
                      ),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(
                          KidDesignTokens.radiusSm(context),
                        ),
                      ),
                      child: Text(
                        category.toUpperCase(),
                        style: KidTypography.labelSmall(context).copyWith(
                          color: categoryColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: KidDesignTokens.iconSm(context),
                          color: const Color(0xFFFFB74D),
                        ),
                        Text(
                          '+$xp',
                          style: KidTypography.labelSmall(context).copyWith(
                            color: const Color(0xFFFFB74D),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: KidDesignTokens.spaceXs(context)),
                Text(
                  title,
                  style: KidTypography.heading3(
                    context,
                  ).copyWith(color: const Color(0xFF1B3A4B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: KidDesignTokens.spaceXxs(context)),
                Text(
                  description,
                  style: KidTypography.bodyMedium(
                    context,
                  ).copyWith(color: const Color(0xFF5A7A8A)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: KidDesignTokens.spaceSm(context)),
          if (isPending)
            _ActionButton(
              label: actionLabel,
              color: categoryColor,
              onTap: onAction,
            )
          else if (isCompleted)
            _CompletedBadge()
          else
            _WaitingBadge(),
        ],
      ),
    );
  }

  Color _categoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'chores':
        return const Color(0xFF4FC3F7);
      case 'school':
        return const Color(0xFF81C784);
      case 'fitness':
        return const Color(0xFFFFB74D);
      default:
        return const Color(0xFFCE93D8);
    }
  }

  IconData _categoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'chores':
        return Icons.home_rounded;
      case 'school':
        return Icons.menu_book_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      default:
        return Icons.rocket_launch_rounded;
    }
  }
}

class _ActionButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({required this.label, required this.color, this.onTap});

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final borderRadius = KidDesignTokens.radiusMd(context);
    final btnHeight = KidDesignTokens.buttonHeight(context);

    return GestureDetector(
      onTapDown: disabled
          ? null
          : (_) {
              setState(() => _pressed = true);
              _controller.forward();
            },
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              _controller.reverse();
              widget.onTap!();
            },
      onTapCancel: () {
        setState(() => _pressed = false);
        _controller.reverse();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: btnHeight,
        constraints: BoxConstraints(
          minWidth: KidDesignTokens.buttonMinWidth(context),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: KidDesignTokens.spaceMd(context),
        ),
        decoration: BoxDecoration(
          color: _pressed
              ? widget.color.withValues(alpha: 0.3)
              : widget.color.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: widget.color.withValues(alpha: 0.4)),
        ),
        child: Center(
          child: Text(
            widget.label,
            style: KidTypography.labelLarge(
              context,
            ).copyWith(color: widget.color),
          ),
        ),
      ),
    );
  }
}

class _CompletedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF66BB6A).withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF66BB6A).withValues(alpha: 0.4),
        ),
      ),
      child: const Icon(
        Icons.check_rounded,
        color: Color(0xFF66BB6A),
        size: 20,
      ),
    );
  }
}

class _WaitingBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final borderRadius = KidDesignTokens.radiusSm(context);

    return Container(
      height: 32,
      padding: EdgeInsets.symmetric(
        horizontal: KidDesignTokens.spaceSm(context),
      ),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Text(
          KidStrings.waiting,
          style: KidTypography.labelSmall(
            context,
          ).copyWith(color: Colors.orange),
        ),
      ),
    );
  }
}
