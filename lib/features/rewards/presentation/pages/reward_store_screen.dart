import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/store_provider.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/wallet_provider.dart';
import 'package:kiddo_child/features/rewards/presentation/pages/store_item_detail_screen.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class RewardStoreScreen extends StatefulWidget {
  const RewardStoreScreen({super.key});

  @override
  State<RewardStoreScreen> createState() => _RewardStoreScreenState();
}

class _RewardStoreScreenState extends State<RewardStoreScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAll());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    final store = context.read<StoreProvider>();
    store.fetchCategories();
    store.fetchFeaturedItems();
    store.fetchSeasonalItems();
    await store.fetchItems(refresh: true);
    if (mounted) await context.read<WalletProvider>().fetchWallet();
  }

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

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search rewardsâ€¦',
                  border: InputBorder.none,
                  filled: false,
                ),
                onSubmitted: (value) =>
                    store.setSearch(value.trim().isEmpty ? null : value.trim()),
              )
            : const Text(
                'Reward Store',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        actions: [
          IconButton(
            tooltip: _showSearch ? 'Close search' : 'Search rewards',
            icon: Icon(
              _showSearch ? Icons.close_rounded : Icons.search_rounded,
            ),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchController.clear();
                  store.setSearch(null);
                }
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: KidTokens.space3),
            child: Center(
              child: QuestBadge(
                icon: Icons.monetization_on_rounded,
                label: '${wallet.redeemCoins}',
                color: KidTokens.marigold700,
                background: KidTokens.surfaceMarigold,
              ),
            ),
          ),
        ],
      ),
      body: store.loading && store.items.isEmpty
          ? const QuestLoading(message: 'Opening the reward shelfâ€¦')
          : RefreshIndicator(
              onRefresh: _refreshAll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (store.error != null && store.items.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.all(KidTokens.space4),
                      sliver: SliverToBoxAdapter(
                        child: QuestErrorState(
                          title: "The reward shelf didn't open",
                          message:
                              'Check your connection, then try again. Your coins are safe.',
                          onRetry: _refreshAll,
                        ),
                      ),
                    )
                  else ...[
                    if (store.featuredItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _buildRail(
                          title: 'Featured',
                          subtitle: 'Hand-picked rewards for your points',
                          items: store.featuredItems,
                        ),
                      ),
                    if (store.seasonalItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _buildRail(
                          title: 'Seasonal',
                          subtitle: 'Limited-time treasures',
                          items: store.seasonalItems,
                          seasonal: true,
                        ),
                      ),
                    SliverToBoxAdapter(child: _buildCategoryFilter(store)),
                    if (store.categories.isNotEmpty)
                      SliverToBoxAdapter(child: _buildCategoryChips(store)),
                    if (store.totalItems > 0)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          KidTokens.space4,
                          KidTokens.space2,
                          KidTokens.space4,
                          KidTokens.space6,
                        ),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 220,
                                childAspectRatio: 0.72,
                                crossAxisSpacing: KidTokens.space3,
                                mainAxisSpacing: KidTokens.space3,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) =>
                                _buildItemCard(context, store.items[index]),
                            childCount: store.items.length,
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          KidTokens.space4,
                          KidTokens.space4,
                          KidTokens.space4,
                          KidTokens.space6,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: QuestEmptyState(
                            icon: Icons.storefront_rounded,
                            title: store.activeCategorySlug == null
                                ? 'No rewards yet'
                                : 'No rewards in this category',
                            message: store.activeCategorySlug == null
                                ? 'Ask a grown-up to add a reward for your points.'
                                : 'Try another category or clear the filter.',
                            actionLabel: store.activeCategorySlug == null
                                ? 'Refresh shelf'
                                : 'Clear filter',
                            onAction: store.activeCategorySlug == null
                                ? _refreshAll
                                : store.clearFilters,
                          ),
                        ),
                      ),
                    if (store.loadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(KidTokens.space4),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildRail({
    required String title,
    required String subtitle,
    required List<Map<String, dynamic>> items,
    bool seasonal = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KidTokens.space4,
            KidTokens.space4,
            KidTokens.space4,
            KidTokens.space2,
          ),
          child: QuestSectionTitle(
            title: title,
            subtitle: subtitle,
            trailing: Icon(
              seasonal
                  ? Icons.auto_awesome_rounded
                  : Icons.local_fire_department_rounded,
              color: seasonal ? KidTokens.marigold700 : KidTokens.sky700,
              size: 20,
            ),
          ),
        ),
        SizedBox(
          height: 208,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: KidTokens.space4),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: KidTokens.space3),
            itemBuilder: (context, index) =>
                _buildFeaturedCard(context, items[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter(StoreProvider store) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KidTokens.space4,
        KidTokens.space5,
        KidTokens.space2,
        KidTokens.space1,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Browse rewards',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (store.activeCategorySlug != null)
            TextButton(
              onPressed: store.clearFilters,
              child: const Text('Clear'),
            ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(StoreProvider store) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: KidTokens.space4),
        children: [
          _buildChip(
            'All',
            null,
            store.activeCategorySlug == null,
            store.clearFilters,
          ),
          ...store.categories.map(
            (category) => _buildChip(
              category['name']?.toString() ?? '',
              category['slug'] as String?,
              store.activeCategorySlug == category['slug'],
              () => store.setCategory(category['slug'] as String?),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(
    String label,
    String? slug,
    bool selected,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: KidTokens.space2),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: KidTokens.surfaceSky,
        labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: selected ? KidTokens.sky700 : KidTokens.inkMuted,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: KidTokens.border),
      ),
    );
  }

  Widget _buildFeaturedCard(BuildContext context, Map<String, dynamic> item) {
    final id = item['_id'] ?? item['id'] ?? '';
    final rarity = item['rarity'] as String?;
    return SizedBox(
      width: 156,
      child: QuestSurface(
        padding: EdgeInsets.zero,
        onTap: () => _openDetail(id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(KidTokens.radiusXl),
              ),
              child: Container(
                height: 104,
                width: double.infinity,
                color: _raritySurface(rarity),
                child: _buildImage(item, size: 40),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(KidTokens.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name']?.toString() ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: KidTokens.midnight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: KidTokens.space1),
                  Row(
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        size: 14,
                        color: KidTokens.marigold700,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${item['coinCost'] ?? 0}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: KidTokens.marigold700,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Spacer(),
                      Text(
                        _rarityLabel(rarity),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _rarityColor(rarity),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, Map<String, dynamic> item) {
    final id = item['_id'] ?? item['id'] ?? '';
    final isOwned = item['isOwned'] == true;
    final rarity = item['rarity'] as String?;

    return QuestSurface(
      padding: EdgeInsets.zero,
      onTap: () => _openDetail(id),
      borderColor: _rarityColor(rarity).withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(KidTokens.radiusXl),
              ),
              child: Container(
                width: double.infinity,
                color: _raritySurface(rarity),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildImage(item, size: 48),
                    if (item['limitedEdition'] == true)
                      const Positioned(
                        top: KidTokens.space2,
                        left: KidTokens.space2,
                        child: QuestBadge(
                          label: 'Limited',
                          icon: Icons.bolt_rounded,
                          color: KidTokens.coral700,
                          background: KidTokens.surfaceCoral,
                        ),
                      ),
                    if (isOwned)
                      const Positioned(
                        top: KidTokens.space2,
                        right: KidTokens.space2,
                        child: QuestBadge(
                          label: 'Owned',
                          icon: Icons.check_rounded,
                          color: KidTokens.leaf700,
                          background: KidTokens.surfaceLeaf,
                        ),
                      ),
                    if (item['isPremium'] == true)
                      const Positioned(
                        bottom: KidTokens.space2,
                        left: KidTokens.space2,
                        child: QuestBadge(
                          label: 'Premium',
                          icon: Icons.star_rounded,
                          color: KidTokens.marigold700,
                          background: KidTokens.surfaceMarigold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(KidTokens.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name']?.toString() ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: KidTokens.space1),
                Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      size: 14,
                      color: KidTokens.marigold700,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${item['coinCost'] ?? 0}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: KidTokens.marigold700,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (rarity != null && rarity != 'common')
                      Text(
                        _rarityLabel(rarity),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: _rarityColor(rarity),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(Map<String, dynamic> item, {required double size}) {
    final imageUrl = item['imageUrl']?.toString() ?? '';
    if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Icon(Icons.shopping_bag_rounded, size: size),
      );
    }
    return Icon(
      Icons.shopping_bag_rounded,
      size: size,
      color: KidTokens.inkMuted,
    );
  }

  void _openDetail(String itemId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StoreItemDetailScreen(itemId: itemId)),
    );
  }
}
