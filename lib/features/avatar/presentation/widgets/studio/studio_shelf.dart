import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_preview.dart';

/// Shelf of items with real previews painted by the plush renderer.
class StudioShelfSliver extends StatelessWidget {
  const StudioShelfSliver({
    super.key,
    required this.items,
    required this.equippedIds,
    required this.ownedIds,
    required this.level,
    required this.onSelect,
    this.coinBalance,
  });

  final List<AvatarItem> items;
  final Set<String> equippedIds;
  final Set<String> ownedIds;
  final int level;
  final ValueChanged<AvatarItem> onSelect;
  final int? coinBalance;

  @override
  Widget build(BuildContext context) {
    final columns = MediaQuery.sizeOf(context).width > 600 ? 4 : 3;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.72,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = items[index];
          return _ShelfCard(
            item: item,
            selected: equippedIds.contains(item.assetId),
            owned: ownedIds.contains(item.assetId),
            free: item.coinCost == 0,
            locked: item.unlockLevel > level,
            coinBalance: coinBalance,
            onTap: () => onSelect(item),
          );
        }, childCount: items.length),
      ),
    );
  }
}

class _ShelfCard extends StatelessWidget {
  const _ShelfCard({
    required this.item,
    required this.selected,
    required this.owned,
    required this.free,
    required this.locked,
    required this.onTap,
    this.coinBalance,
  });

  final AvatarItem item;
  final bool selected;
  final bool owned;
  final bool free;
  final bool locked;
  final int? coinBalance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final usable = owned || free;
    final stateLabel = locked
        ? 'locked until level ${item.unlockLevel}'
        : selected && usable
        ? 'worn'
        : selected
        ? 'trying on'
        : free
        ? 'free'
        : owned
        ? 'owned'
        : '${item.coinCost} coins';

    return Semantics(
      selected: selected,
      button: !locked,
      enabled: !locked,
      label: '${item.name}, $stateLabel',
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
                  color: locked
                      ? KidTokens.cloud300
                      : selected
                      ? KidTokens.marigold
                      : KidTokens.cloud300,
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
                      free: free,
                      unlockLevel: item.unlockLevel,
                      cost: item.coinCost,
                      coinBalance: coinBalance,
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
    required this.free,
    required this.unlockLevel,
    required this.cost,
    this.coinBalance,
  });

  final bool selected;
  final bool locked;
  final bool owned;
  final bool free;
  final int unlockLevel;
  final int cost;
  final int? coinBalance;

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
          const Icon(Icons.lock_rounded, size: 11, color: KidTokens.coral700),
          const SizedBox(width: 3),
          Text(
            'Level $unlockLevel',
            style: style.copyWith(color: KidTokens.coral700),
          ),
        ],
      );
    }
    final usable = owned || free;
    if (selected && usable) {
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
    if (selected) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.visibility_rounded,
            size: 11,
            color: KidTokens.sky700,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              'Trying on',
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: KidTokens.sky700),
            ),
          ),
        ],
      );
    }
    if (free) {
      return Text('Free', style: style.copyWith(color: KidTokens.leaf700));
    }
    if (owned) {
      return const Text('Owned', style: style);
    }
    final affordable = coinBalance == null || cost <= coinBalance!;
    final color = affordable ? KidTokens.marigold700 : KidTokens.coral700;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.monetization_on_rounded, size: 11, color: color),
        const SizedBox(width: 3),
        Text('$cost', style: style.copyWith(color: color)),
      ],
    );
  }
}
