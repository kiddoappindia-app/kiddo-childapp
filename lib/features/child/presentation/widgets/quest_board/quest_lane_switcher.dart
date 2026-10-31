import 'package:flutter/material.dart';
import 'package:kiddo_shared/constants/quest_board_copy.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

import 'quest_task_style.dart';

/// Segmented lane switcher used on phones so three lanes never become three
/// cramped columns. Each segment shows the lane name and its live count.
class QuestLaneSwitcher extends StatelessWidget {
  const QuestLaneSwitcher({
    super.key,
    required this.selectedIndex,
    required this.counts,
    required this.onChanged,
  });

  final int selectedIndex;
  final List<int> counts;
  final ValueChanged<int> onChanged;

  static const List<String> _labels = [
    QuestBoardCopy.laneActive,
    QuestBoardCopy.laneReview,
    QuestBoardCopy.laneDone,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(KidTokens.space1),
      decoration: BoxDecoration(
        color: KidTokens.muted,
        borderRadius: BorderRadius.circular(KidTokens.radiusFull),
        border: Border.all(color: KidTokens.border),
      ),
      child: Row(
        children: [
          for (var index = 0; index < _labels.length; index++)
            Expanded(
              child: _LaneTab(
                label: _labels[index],
                count: index < counts.length ? counts[index] : 0,
                accent: QuestTaskStyle.accentForLane(QuestLane.values[index]),
                selected: selectedIndex == index,
                onTap: () => onChanged(index),
              ),
            ),
        ],
      ),
    );
  }
}

class _LaneTab extends StatelessWidget {
  const _LaneTab({
    required this.label,
    required this.count,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = selected
        ? QuestTaskStyle.foregroundOn(accent)
        : KidTokens.inkMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: QuestBoardCopy.laneSemantics(label, count),
      child: Material(
        color: KidTokens.card.withValues(alpha: 0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(KidTokens.radiusFull),
          child: AnimatedContainer(
            duration: KidTokens.durationFast,
            curve: KidTokens.ease,
            padding: const EdgeInsets.symmetric(
              horizontal: KidTokens.space1,
              vertical: KidTokens.space2,
            ),
            decoration: BoxDecoration(
              color: selected ? accent : KidTokens.card.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(KidTokens.radiusFull),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? foreground.withValues(alpha: 0.16)
                        : KidTokens.card,
                    borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected ? foreground : KidTokens.inkMuted,
                      fontWeight: FontWeight.w800,
                    ),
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

