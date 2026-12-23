import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/rewards/presentation/controllers/store_provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final store = context.read<StoreProvider>();
      store.fetchInventory();
      store.fetchEquipped();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Inventory'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All items'),
            Tab(text: 'Equipped'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildInventoryList(store), _buildEquippedList(store)],
      ),
    );
  }

  Widget _buildInventoryList(StoreProvider store) {
    if (store.loading) {
      return const QuestLoading(message: 'Checking your bag…');
    }
    if (store.inventory.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(KidTokens.space4),
        children: const [
          SizedBox(height: 36),
          QuestEmptyState(
            icon: Icons.inventory_2_rounded,
            title: 'No items yet',
            message:
                'Open the Avatar Studio to see shop items and dress up your look.',
          ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await store.fetchInventory();
        await store.fetchEquipped();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(KidTokens.space4),
        itemCount: store.inventory.length,
        itemBuilder: (_, index) =>
            _buildInventoryItem(store.inventory[index], store),
      ),
    );
  }

  Widget _buildEquippedList(StoreProvider store) {
    if (store.loading) {
      return const QuestLoading(message: 'Checking your look…');
    }
    if (store.equipped.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(KidTokens.space4),
        children: const [
          SizedBox(height: 36),
          QuestEmptyState(
            icon: Icons.checkroom_rounded,
            title: 'No items equipped',
            message: 'Equip an item from your bag to wear it.',
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(KidTokens.space4),
      itemCount: store.equipped.length,
      itemBuilder: (_, index) =>
          _buildInventoryItem(store.equipped[index], store),
    );
  }

  Widget _buildInventoryItem(Map<String, dynamic> item, StoreProvider store) {
    final id = item['_id'] ?? item['id'] ?? '';
    final isEquipped = item['isEquipped'] == true;
    final itemData = item['itemId'] as Map<String, dynamic>?;
    final itemName =
        item['itemName'] as String? ??
        itemData?['name'] as String? ??
        'Unknown item';
    final coinCost = item['coinCost'] as int? ?? 0;
    final rarity =
        item['rarity'] as String? ?? itemData?['rarity'] as String? ?? 'common';
    final imageUrl = itemData?['imageUrl'] as String? ?? '';

    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space2),
      padding: const EdgeInsets.all(KidTokens.space3),
      onTap: () => _showItemOptions(context, item, store),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            child: Container(
              width: 48,
              height: 48,
              color: KidTokens.background,
              child: imageUrl.isNotEmpty
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.shopping_bag_rounded,
                        color: KidTokens.inkMuted,
                      ),
                    )
                  : const Icon(
                      Icons.shopping_bag_rounded,
                      color: KidTokens.inkMuted,
                    ),
            ),
          ),
          const SizedBox(width: KidTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$coinCost coins · $rarity',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: KidTokens.space2),
          TextButton.icon(
            onPressed: () async {
              if (isEquipped) {
                final ok = await store.unequipItem(id);
                if (!mounted || !ok) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('$itemName unequipped')));
              } else {
                final ok = await store.equipItem(id);
                if (!mounted || !ok) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('$itemName equipped!')));
              }
            },
            icon: Icon(
              isEquipped ? Icons.check_circle_rounded : Icons.checkroom_rounded,
              size: 18,
              color: isEquipped ? KidTokens.leaf700 : KidTokens.sky700,
            ),
            label: Text(
              isEquipped ? 'Equipped' : 'Equip',
              style: TextStyle(
                fontSize: 12,
                color: isEquipped ? KidTokens.leaf700 : KidTokens.sky700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showItemOptions(
    BuildContext context,
    Map<String, dynamic> item,
    StoreProvider store,
  ) {
    final id = item['_id'] ?? item['id'] ?? '';
    final isEquipped = item['isEquipped'] == true;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                isEquipped ? Icons.checkroom : Icons.checkroom_outlined,
              ),
              title: Text(isEquipped ? 'Unequip' : 'Equip'),
              onTap: () async {
                Navigator.pop(ctx);
                if (isEquipped) {
                  await store.unequipItem(id);
                } else {
                  await store.equipItem(id);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
