import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

/// Canonical category rail for the studio.
class StudioRail extends StatelessWidget {
  const StudioRail({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelect,
    this.counts = const {},
  });

  final List<AvatarItemCategory> categories;
  final AvatarItemCategory selected;
  final ValueChanged<AvatarItemCategory> onSelect;
  final Map<AvatarItemCategory, int> counts;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final active = category == selected;
          final count = counts[category];
          return Semantics(
            selected: active,
            button: true,
            child: InkWell(
              onTap: () => onSelect(category),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: active ? KidTokens.midnight : KidTokens.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? KidTokens.midnight : KidTokens.cloud300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      category.icon,
                      size: 15,
                      color: active ? KidTokens.white : KidTokens.inkMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category.label,
                      style: TextStyle(
                        fontFamily: KidTokens.fontBody,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active ? KidTokens.white : KidTokens.midnight,
                      ),
                    ),
                    if (count != null && count > 0) ...[
                      const SizedBox(width: 4),
                      Text(
                        '$count',
                        style: TextStyle(
                          fontFamily: KidTokens.fontBody,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? KidTokens.white.withValues(alpha: 0.6)
                              : KidTokens.inkMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
