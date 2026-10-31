import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class KidFloatingNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;

  const KidFloatingNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}

/// Quest Atlas floating bottom navigation.
///
/// The shell keeps a single light palette: a white card floating over the
/// cloud background, a soft sky pill for the current destination, and Nunito
/// Sans labels from the app text theme.
class KidFloatingNav extends StatelessWidget {
  final int currentIndex;
  final List<KidFloatingNavItem> items;
  final void Function(int index) onTap;

  const KidFloatingNav({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        KidTokens.space3,
        0,
        KidTokens.space3,
        bottomInset + KidTokens.space2,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            padding: const EdgeInsets.all(KidTokens.space1),
            decoration: BoxDecoration(
              color: KidTokens.card,
              borderRadius: BorderRadius.circular(KidTokens.radius2xl),
              border: Border.all(color: KidTokens.border),
              boxShadow: KidTokens.shadowMd,
            ),
            child: Row(
              children: items.asMap().entries.map((entry) {
                final index = entry.key;
                return Expanded(
                  child: _NavItem(
                    item: entry.value,
                    isActive: index == currentIndex,
                    onTap: () => onTap(index),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final KidFloatingNavItem item;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = isActive ? KidTokens.midnight : KidTokens.inkMuted;

    return Semantics(
      button: true,
      selected: isActive,
      label: item.label,
      child: Material(
        color: KidTokens.card.withValues(alpha: 0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KidTokens.radiusXl),
          child: AnimatedContainer(
            duration: KidTokens.durationFast,
            curve: KidTokens.ease,
            padding: const EdgeInsets.symmetric(
              horizontal: 2,
              vertical: KidTokens.space2,
            ),
            decoration: BoxDecoration(
              color: isActive ? KidTokens.surfaceSky : KidTokens.card.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(KidTokens.radiusXl),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? item.activeIcon : item.icon,
                  color: isActive ? KidTokens.sky700 : KidTokens.inkMuted,
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground,
                    fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: KidTokens.trackingNormal,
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

