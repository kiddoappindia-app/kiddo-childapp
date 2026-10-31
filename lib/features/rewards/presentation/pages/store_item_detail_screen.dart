import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/store_provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class StoreItemDetailScreen extends StatelessWidget {
  final String itemId;

  const StoreItemDetailScreen({super.key, required this.itemId});

  Color _rarityColor(String? rarity) {
    switch (rarity) {
      case 'rare':
        return KidTokens.sky700;
      case 'epic':
        return KidTokens.midnight700;
      case 'legendary':
        return KidTokens.marigold700;
      case 'mythic':
        return KidTokens.coral700;
      default:
        return KidTokens.inkMuted;
    }
  }

  Color _raritySurface(String? rarity) {
    switch (rarity) {
      case 'rare':
        return KidTokens.surfaceSky;
      case 'epic':
        return KidTokens.cloud200;
      case 'legendary':
        return KidTokens.surfaceMarigold;
      case 'mythic':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.background;
    }
  }

  String _rarityLabel(String? rarity) {
    switch (rarity) {
      case 'rare':
        return 'Rare';
      case 'epic':
        return 'Epic';
      case 'legendary':
        return 'Legendary';
      case 'mythic':
        return 'Mythic';
      default:
        return 'Common';
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final wallet = context.watch<WalletProvider>();
    final item = store.itemDetail;
    final rarity = item?['rarity'] as String?;

    return Scaffold(
      appBar: AppBar(title: Text(item?['name']?.toString() ?? 'Reward')),
      body: store.loading
          ? const QuestLoading(message: 'Opening this rewardâ€¦')
          : item == null
          ? Padding(
              padding: const EdgeInsets.all(KidTokens.space4),
              child: QuestEmptyState(
                icon: Icons.search_off_rounded,
                title: 'Reward not found',
                message:
                    'This reward may have been removed. Go back and pick another one.',
                actionLabel: 'Go back',
                onAction: () => Navigator.pop(context),
              ),
            )
          : RefreshIndicator(
              onRefresh: () => store.fetchItemDetail(itemId),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(KidTokens.space4),
                children: [
                  Center(
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: _raritySurface(rarity),
                        borderRadius: BorderRadius.circular(KidTokens.radiusXl),
                        border: Border.all(color: KidTokens.border),
                      ),
                      child: _buildImage(item),
                    ),
                  ),
                  const SizedBox(height: KidTokens.space4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item['name']?.toString() ?? '',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: KidTokens.midnight,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      const SizedBox(width: KidTokens.space2),
                      QuestBadge(
                        label: _rarityLabel(rarity),
                        icon: Icons.auto_awesome_rounded,
                        color: _rarityColor(rarity),
                        background: _raritySurface(rarity),
                      ),
                    ],
                  ),
                  if (item['description'] != null &&
                      item['description'].toString().isNotEmpty) ...[
                    const SizedBox(height: KidTokens.space2),
                    Text(
                      item['description'].toString(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: KidTokens.inkMuted,
                        height: KidTokens.lineHeightRelaxed,
                      ),
                    ),
                  ],
                  const SizedBox(height: KidTokens.space4),
                  QuestSurface(
                    child: Column(
                      children: [
                        _pricePanel(context, item),
                        if (((item['rewardPointCost'] as num?)?.toInt() ?? 0) >
                            0) ...[
                          const SizedBox(height: KidTokens.space2),
                          Row(
                            children: [
                              const Icon(
                                Icons.stars_rounded,
                                color: KidTokens.sky700,
                                size: 18,
                              ),
                              const SizedBox(width: KidTokens.space1),
                              Text(
                                '${item['rewardPointCost']} reward points',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: KidTokens.sky700,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (((item['unlockLevel'] as num?)?.toInt() ?? 0) > 1) ...[
                    const SizedBox(height: KidTokens.space2),
                    QuestSurface(
                      color: KidTokens.surfaceMarigold,
                      borderColor: KidTokens.marigold.withValues(alpha: 0.45),
                      padding: const EdgeInsets.all(KidTokens.space3),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            color: KidTokens.marigold700,
                            size: 20,
                          ),
                          const SizedBox(width: KidTokens.space2),
                          Expanded(
                            child: Text(
                              'Unlocks at level ${item['unlockLevel']}',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: KidTokens.marigold700,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (item['limitedEdition'] == true ||
                      item['isPremium'] == true) ...[
                    const SizedBox(height: KidTokens.space2),
                    Wrap(
                      spacing: KidTokens.space2,
                      runSpacing: KidTokens.space2,
                      children: [
                        if (item['limitedEdition'] == true)
                          const QuestBadge(
                            label: 'Limited edition',
                            icon: Icons.bolt_rounded,
                            color: KidTokens.coral700,
                            background: KidTokens.surfaceCoral,
                          ),
                        if (item['isPremium'] == true)
                          const QuestBadge(
                            label: 'Premium',
                            icon: Icons.star_rounded,
                            color: KidTokens.marigold700,
                            background: KidTokens.surfaceMarigold,
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: KidTokens.space5),
                  _buildPurchaseSection(context, item, store, wallet),
                ],
              ),
            ),
    );
  }

  Widget _buildImage(Map<String, dynamic> item) {
    final imageUrl = item['imageUrl']?.toString() ?? '';
    if (imageUrl.isEmpty) {
      return const Icon(
        Icons.card_giftcard_rounded,
        size: 64,
        color: KidTokens.inkMuted,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(KidTokens.radiusXl),
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(
          Icons.card_giftcard_rounded,
          size: 64,
          color: KidTokens.inkMuted,
        ),
      ),
    );
  }

  Widget _pricePanel(BuildContext context, Map<String, dynamic> item) {
    final cost = (item['coinCost'] as num?)?.toInt() ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KidTokens.space3),
      decoration: BoxDecoration(
        color: KidTokens.surfaceMarigold,
        borderRadius: BorderRadius.circular(KidTokens.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: KidTokens.marigold700,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                color: KidTokens.marigold700,
                size: 20,
              ),
              const SizedBox(width: KidTokens.space1),
              Text(
                '$cost coins',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: KidTokens.marigold700,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseSection(
    BuildContext context,
    Map<String, dynamic> item,
    StoreProvider store,
    WalletProvider wallet,
  ) {
    final isOwned = item['isOwned'] == true;
    final pendingApproval = item['pendingApproval'] != null;
    final requiresApproval = item['parentApprovalRequired'] == true;
    final itemCost = (item['coinCost'] as num?)?.toInt() ?? 0;
    final hasEnoughCoins = wallet.redeemCoins >= itemCost;
    final unlockLevel = (item['unlockLevel'] as num?)?.toInt() ?? 1;
    final hasLevel = wallet.currentLevel >= unlockLevel;

    if (isOwned) {
      return const _StatusPanel(
        icon: Icons.check_circle_rounded,
        title: 'Owned',
        message: 'This reward is already in your collection.',
        color: KidTokens.leaf700,
        surface: KidTokens.surfaceLeaf,
      );
    }

    if (pendingApproval) {
      return const _StatusPanel(
        icon: Icons.hourglass_top_rounded,
        title: 'Approval pending',
        message: 'A grown-up will check this purchase soon.',
        color: KidTokens.marigold700,
        surface: KidTokens.surfaceMarigold,
      );
    }

    if (!hasLevel) {
      return _StatusPanel(
        icon: Icons.lock_rounded,
        title: 'Level $unlockLevel required',
        message: 'Keep finishing quests to unlock this reward.',
        color: KidTokens.inkMuted,
        surface: KidTokens.background,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: hasEnoughCoins && !store.loading
              ? () => _handlePurchase(context, item, store)
              : null,
          icon: const Icon(Icons.shopping_cart_rounded),
          label: Text(
            hasEnoughCoins ? 'Buy for $itemCost coins' : 'Not enough coins',
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            backgroundColor: KidTokens.sky,
            foregroundColor: KidTokens.midnight,
          ),
        ),
        if (!hasEnoughCoins) ...[
          const SizedBox(height: KidTokens.space2),
          Text(
            'You have ${wallet.redeemCoins} coins. '
            'Need ${itemCost - wallet.redeemCoins} more.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: KidTokens.coral700,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        if (requiresApproval) ...[
          const SizedBox(height: KidTokens.space2),
          Text(
            'This purchase requires parent approval.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: KidTokens.marigold700,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _handlePurchase(
    BuildContext context,
    Map<String, dynamic> item,
    StoreProvider store,
  ) async {
    final id = item['_id'] ?? item['id'] ?? '';
    final requiresApproval = item['parentApprovalRequired'] == true;

    if (requiresApproval) {
      final result = await store.requestPurchase(id);
      if (result != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Purchase request sent to your parent for approval.'),
          ),
        );
        store.fetchItemDetail(id);
      }
      return;
    }

    final result = await store.purchaseItem(id);
    if (result != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Purchased ${item['name']}!')));
      store.fetchItemDetail(id);
      if (context.mounted) context.read<WalletProvider>().fetchWallet();
    } else if (store.error != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(store.error!)));
    }
  }
}

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
    required this.surface,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return QuestSurface(
      color: surface,
      borderColor: color.withValues(alpha: 0.4),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
