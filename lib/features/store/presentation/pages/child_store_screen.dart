import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/store/presentation/controllers/child_store_provider.dart';
import 'package:kiddo_shared/models/store_v2.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class ChildStoreScreen extends StatefulWidget {
  const ChildStoreScreen({super.key});

  @override
  State<ChildStoreScreen> createState() => _ChildStoreScreenState();
}

class _ChildStoreScreenState extends State<ChildStoreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ChildStoreProvider>();
      provider.loadItems();
      final childId = context.read<AuthProvider>().user?.id;
      if (childId != null) provider.loadMyRedemptions(childId);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'physical':
        return KidTokens.sky700;
      case 'digital':
        return KidTokens.midnight700;
      case 'privilege':
        return KidTokens.marigold700;
      case 'coupon':
        return KidTokens.leaf700;
      case 'experience':
        return KidTokens.coral700;
      default:
        return KidTokens.inkMuted;
    }
  }

  Color _typeSurface(String type) {
    switch (type) {
      case 'physical':
        return KidTokens.surfaceSky;
      case 'digital':
        return KidTokens.cloud200;
      case 'privilege':
        return KidTokens.surfaceMarigold;
      case 'coupon':
        return KidTokens.surfaceLeaf;
      case 'experience':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.background;
    }
  }

  @override
  Widget build(BuildContext context) {
    final coins = context.watch<AuthProvider>().user?.points ?? 0;
    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: AppBar(
        title: const Text('Shop', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: KidTokens.space3),
            child: Center(
              child: QuestBadge(
                icon: Icons.monetization_on_rounded,
                label: '$coins',
                color: KidTokens.marigold700,
                background: KidTokens.surfaceMarigold,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: KidTokens.sky,
          labelColor: KidTokens.midnight,
          unselectedLabelColor: KidTokens.inkMuted,
          tabs: const [
            Tab(text: 'Shop', icon: Icon(Icons.storefront_rounded)),
            Tab(text: 'My Rewards', icon: Icon(Icons.receipt_long_rounded)),
          ],
        ),
      ),
      body: Consumer<ChildStoreProvider>(
        builder: (context, provider, _) {
          if (provider.loading && provider.items.isEmpty) {
            return const QuestLoading(message: 'Opening the store…');
          }
          if (provider.error != null && provider.items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(KidTokens.space4),
              child: QuestErrorState(
                title: "The store didn't open",
                message:
                    'Check your connection, then try again. Your coins are safe.',
                onRetry: provider.loadItems,
              ),
            );
          }
          return TabBarView(
            controller: _tabController,
            children: [_buildShopTab(provider), _buildMyRewardsTab(provider)],
          );
        },
      ),
    );
  }

  Widget _buildShopTab(ChildStoreProvider provider) {
    if (provider.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: provider.loadItems,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(KidTokens.space4),
          children: [
            const SizedBox(height: 36),
            QuestEmptyState(
              icon: Icons.storefront_rounded,
              title: 'No rewards yet',
              message:
                  'Ask your parent to add rewards you can unlock with your coins.',
              actionLabel: 'Check again',
              onAction: provider.loadItems,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadItems,
      child: GridView.builder(
        padding: const EdgeInsets.all(KidTokens.space4),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: KidTokens.space3,
          crossAxisSpacing: KidTokens.space3,
          childAspectRatio: 0.72,
        ),
        itemCount: provider.items.length,
        itemBuilder: (context, index) =>
            _buildStoreItemCard(provider.items[index]),
      ),
    );
  }

  Widget _buildStoreItemCard(StoreItem item) {
    return StoreItemCard(
      item: item,
      onTap: () => _showItemDetail(item),
      onRedeem: () => _redeemItem(item),
    );
  }

  Widget _buildMyRewardsTab(ChildStoreProvider provider) {
    if (provider.myRedemptions.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          final childId = context.read<AuthProvider>().user?.id;
          if (childId != null) await provider.loadMyRedemptions(childId);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(KidTokens.space4),
          children: [
            const SizedBox(height: 36),
            QuestEmptyState(
              icon: Icons.receipt_long_rounded,
              title: 'No rewards yet',
              message: 'Redeem items from the shop to see them here.',
              color: KidTokens.marigold700,
              background: KidTokens.surfaceMarigold,
              actionLabel: 'Check again',
              onAction: () {
                final childId = context.read<AuthProvider>().user?.id;
                if (childId != null) provider.loadMyRedemptions(childId);
              },
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final childId = context.read<AuthProvider>().user?.id;
        if (childId != null) await provider.loadMyRedemptions(childId);
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(KidTokens.space4),
        itemCount: provider.myRedemptions.length,
        separatorBuilder: (_, _) => const SizedBox(height: KidTokens.space2),
        itemBuilder: (context, index) =>
            _buildRedemptionCard(provider.myRedemptions[index]),
      ),
    );
  }

  Widget _buildRedemptionCard(StoreRedemption redemption) {
    final status = _redemptionStatus(redemption.status);
    return QuestSurface(
      padding: const EdgeInsets.all(KidTokens.space3),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: status.$3,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            child: Icon(status.$2, color: status.$1, size: 22),
          ),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  redemption.storeItem?.title ?? 'Reward',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  status.$4,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: status.$1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          Text(
            '-${redemption.coinsCost}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: KidTokens.marigold700,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 3),
          const Icon(
            Icons.monetization_on_rounded,
            size: 14,
            color: KidTokens.marigold700,
          ),
        ],
      ),
    );
  }

  (Color, IconData, Color, String) _redemptionStatus(String status) {
    switch (status) {
      case 'approved':
        return (
          KidTokens.sky700,
          Icons.check_rounded,
          KidTokens.surfaceSky,
          'Approved',
        );
      case 'fulfilled':
        return (
          KidTokens.leaf700,
          Icons.check_circle_rounded,
          KidTokens.surfaceLeaf,
          'Fulfilled',
        );
      case 'rejected':
        return (
          KidTokens.coral700,
          Icons.cancel_rounded,
          KidTokens.surfaceCoral,
          'Rejected',
        );
      case 'cancelled':
        return (
          KidTokens.inkMuted,
          Icons.cancel_outlined,
          KidTokens.background,
          'Cancelled',
        );
      default:
        return (
          KidTokens.marigold700,
          Icons.hourglass_top_rounded,
          KidTokens.surfaceMarigold,
          'Pending approval',
        );
    }
  }

  void _showItemDetail(StoreItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.62,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        expand: false,
        builder: (ctx, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(KidTokens.space5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: _typeSurface(item.type),
                    borderRadius: BorderRadius.circular(KidTokens.radiusLg),
                  ),
                  child: Icon(
                    Icons.card_giftcard_rounded,
                    color: _typeColor(item.type),
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: KidTokens.space3),
              Center(
                child: Text(
                  item.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: KidTokens.space1),
              Center(
                child: QuestBadge(
                  label: item.typeLabel,
                  icon: Icons.sell_rounded,
                  color: _typeColor(item.type),
                  background: _typeSurface(item.type),
                ),
              ),
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: KidTokens.space4),
                Text(
                  item.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: KidTokens.inkMuted,
                    height: KidTokens.lineHeightRelaxed,
                  ),
                ),
              ],
              const SizedBox(height: KidTokens.space4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(KidTokens.space3),
                decoration: BoxDecoration(
                  color: KidTokens.surfaceMarigold,
                  borderRadius: BorderRadius.circular(KidTokens.radiusMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: KidTokens.marigold700,
                    ),
                    const SizedBox(width: KidTokens.space1),
                    Text(
                      '${item.coinsCost} coins',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: KidTokens.marigold700,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KidTokens.space4),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: item.isAvailable
                      ? () {
                          Navigator.pop(ctx);
                          _redeemItem(item);
                        }
                      : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: KidTokens.sky,
                    foregroundColor: KidTokens.midnight,
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(item.isAvailable ? 'Redeem' : 'Unavailable'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _redeemItem(StoreItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Redeem "${item.title}"?'),
        content: Text('This will cost ${item.coinsCost} coins.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final childId = context.read<AuthProvider>().user?.id;
    if (childId == null || childId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in again to redeem rewards.'),
        ),
      );
      return;
    }
    try {
      await context.read<ChildStoreProvider>().redeemItem(item.id, childId);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Redeemed "${item.title}"!')));
        context.read<ChildStoreProvider>().loadMyRedemptions(childId);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not redeem this reward: $error')),
        );
      }
    }
  }
}

class StoreItemCard extends StatelessWidget {
  const StoreItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRedeem,
  });

  final StoreItem item;
  final VoidCallback onTap;
  final VoidCallback onRedeem;

  Color get _color {
    switch (item.type) {
      case 'physical':
        return KidTokens.sky700;
      case 'digital':
        return KidTokens.midnight700;
      case 'privilege':
        return KidTokens.marigold700;
      case 'coupon':
        return KidTokens.leaf700;
      case 'experience':
        return KidTokens.coral700;
      default:
        return KidTokens.inkMuted;
    }
  }

  Color get _surface {
    switch (item.type) {
      case 'physical':
        return KidTokens.surfaceSky;
      case 'digital':
        return KidTokens.cloud200;
      case 'privilege':
        return KidTokens.surfaceMarigold;
      case 'coupon':
        return KidTokens.surfaceLeaf;
      case 'experience':
        return KidTokens.surfaceCoral;
      default:
        return KidTokens.background;
    }
  }

  @override
  Widget build(BuildContext context) {
    return QuestSurface(
      padding: const EdgeInsets.all(KidTokens.space3),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 58,
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.card_giftcard_rounded, color: _color, size: 28),
                Positioned(
                  bottom: KidTokens.space1,
                  right: KidTokens.space1,
                  child: Text(item.icon, style: const TextStyle(fontSize: 18)),
                ),
              ],
            ),
          ),
          const SizedBox(height: KidTokens.space2),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: KidTokens.midnight,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.monetization_on_rounded,
                size: 14,
                color: KidTokens.marigold700,
              ),
              const SizedBox(width: 3),
              Text(
                '${item.coinsCost}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: KidTokens.marigold700,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (!item.isInStock)
            const QuestBadge(
              label: 'Out of stock',
              icon: Icons.inventory_2_outlined,
              color: KidTokens.coral700,
              background: KidTokens.surfaceCoral,
            )
          else if (item.isAvailable)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onRedeem,
                style: FilledButton.styleFrom(
                  backgroundColor: KidTokens.sky,
                  foregroundColor: KidTokens.midnight,
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(
                    horizontal: KidTokens.space2,
                  ),
                  textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('Redeem'),
              ),
            )
          else
            const QuestBadge(
              label: 'Unavailable',
              icon: Icons.schedule_rounded,
              color: KidTokens.inkMuted,
              background: KidTokens.background,
            ),
        ],
      ),
    );
  }
}
