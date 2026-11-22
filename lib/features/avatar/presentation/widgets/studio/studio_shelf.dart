import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_preview.dart';

/// Shelf of items with real previews painted by the plush renderer.
class StudioShelf extends StatelessWidget {
  const StudioShelf({
    super.key,
    required this.items,
    required this.equippedIds,
    required this.ownedIds,
    required this.level,
    required this.onSelect,
  });

  final List<AvatarItem> items;
  final Set<String> equippedIds;
  final Set<String> ownedIds;
  final int level;
  final ValueChanged<AvatarItem> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 600 ? 4 : 3;
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.72,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return _ShelfCard(
              item: item,
              selected: equippedIds.contains(item.assetId),
              owned: ownedIds.contains(item.assetId) || item.coinCost == 0,
              locked: item.unlockLevel > level,
              onTap: () => onSelect(item),
            );
          },
        );
      },
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    required this.item,
    required this.selected,
    required this.owned,
    required this.locked,
    required this.onTap,
  });

  final AvatarItem item;
  final bool selected;
  final bool owned;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: item.name,
      child: Opacity(
        opacity: locked ? 0.55 : 1,
        child: Material(
          color: KidTokens.card,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: locked ? null : onTap,
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? KidTokens.marigold : KidTokens.cloud300,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                children: [
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: FittedBox(child: buildItemPreview(item, size: 64)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Flexible(
                    flex: 3,
                    child: Text(
                      item.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: KidTokens.fontBody,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: KidTokens.midnight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 16,
                    child: _Badge(
                      selected: selected,
                      locked: locked,
                      owned: owned,
                      unlockLevel: item.unlockLevel,
                      cost: item.coinCost,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.selected,
    required this.locked,
    required this.owned,
    required this.unlockLevel,
    required this.cost,
  });

  final bool selected;
  final bool locked;
  final bool owned;
  final int unlockLevel;
  final int cost;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontFamily: KidTokens.fontBody,
      fontSize: 9.5,
      fontWeight: FontWeight.w700,
      color: KidTokens.inkMuted,
    );
    if (locked) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lock_rounded, size: 11, color: KidTokens.inkMuted),
          const SizedBox(width: 3),
          Text('Lv $unlockLevel', style: style),
        ],
      );
    }
    if (selected) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check_circle_rounded, size: 12, color: KidTokens.marigold),
          SizedBox(width: 3),
          Text(
            'Worn',
            style: TextStyle(
              fontFamily: KidTokens.fontBody,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: KidTokens.marigold700,
            ),
          ),
        ],
      );
    }
    if (owned) {
      return const Text('Owned', style: style);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.monetization_on_rounded,
          size: 11,
          color: KidTokens.marigold700,
        ),
        const SizedBox(width: 3),
        Text('$cost', style: style.copyWith(color: KidTokens.marigold700)),
      ],
    );
  }
}
