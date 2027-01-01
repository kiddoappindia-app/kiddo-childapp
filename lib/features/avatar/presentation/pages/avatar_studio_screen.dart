import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/auth/presentation/controllers/auth_provider.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_studio_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_animation_mapping.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_rail.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_shelf.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/studio/studio_stage.dart';

class AvatarStudioScreen extends StatefulWidget {
  final bool isOnboarding;
  final VoidCallback? onComplete;

  const AvatarStudioScreen({
    super.key,
    this.isOnboarding = false,
    this.onComplete,
  });

  @override
  State<AvatarStudioScreen> createState() => _AvatarStudioScreenState();
}

class _AvatarStudioScreenState extends State<AvatarStudioScreen> {
  late Future<void> _loadFuture;
  bool _showSearchBar = false;
  bool _showFilters = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _itemsScrollController = ScrollController();
  Timer? _animationTimer;

  static const List<AvatarItemCategory> _categories = [
    AvatarItemCategory.hair,
    AvatarItemCategory.eyes,
    AvatarItemCategory.eyebrows,
    AvatarItemCategory.mouth,
    AvatarItemCategory.skin,
    AvatarItemCategory.shirt,
    AvatarItemCategory.pants,
    AvatarItemCategory.shoes,
    AvatarItemCategory.hat,
    AvatarItemCategory.glasses,
    AvatarItemCategory.accessory,
    AvatarItemCategory.backpack,
    AvatarItemCategory.pet,
    AvatarItemCategory.animation,
    AvatarItemCategory.pose,
  ];

  @override
  void initState() {
    super.initState();
    final loadCompleter = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        if (!loadCompleter.isCompleted) loadCompleter.complete();
        return;
      }
      try {
        await context.read<AvatarProvider>().loadInitialData();
        if (!loadCompleter.isCompleted) loadCompleter.complete();
      } catch (e) {
        if (!loadCompleter.isCompleted) loadCompleter.completeError(e);
      }
    });
    _loadFuture = loadCompleter.future;
    _itemsScrollController.addListener(_onItemsScroll);
  }

  @override
  void dispose() {
    _animationTimer?.cancel();
    _searchController.dispose();
    _itemsScrollController.removeListener(_onItemsScroll);
    _itemsScrollController.dispose();
    super.dispose();
  }

  void _onItemsScroll() {
    final provider = context.read<AvatarProvider>();
    if (_itemsScrollController.position.pixels >=
        _itemsScrollController.position.maxScrollExtent - 200) {
      provider.loadMoreItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    return Scaffold(
      backgroundColor: KidTokens.background,
      appBar: _buildAppBar(provider),
      body: FutureBuilder(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoading();
          }
          if (provider.error != null && !provider.initialLoadDone) {
            return _buildError(provider);
          }
          return _buildBody(provider);
        },
      ),
      bottomNavigationBar: _buildSaveBar(provider),
    );
  }

  PreferredSizeWidget _buildAppBar(AvatarProvider provider) {
    return AppBar(
      backgroundColor: KidTokens.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: KidTokens.midnight),
        onPressed: _handleBack,
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  'Avatar Studio',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: KidTokens.fontDisplay,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: KidTokens.midnight,
                  ),
                ),
              ),
              if (provider.hasUnsavedChanges) ...[
                const SizedBox(width: 6),
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: KidTokens.coral,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const Text(
            'Your plush companion',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: KidTokens.fontBody,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: KidTokens.inkMuted,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Search',
          icon: Icon(
            Icons.search_rounded,
            color: _showSearchBar ? KidTokens.sky700 : KidTokens.midnight,
          ),
          onPressed: () => setState(() => _showSearchBar = !_showSearchBar),
        ),
        IconButton(
          tooltip: 'Filters',
          icon: Icon(
            Icons.tune_rounded,
            color: _showFilters ? KidTokens.sky700 : KidTokens.midnight,
          ),
          onPressed: () => setState(() => _showFilters = !_showFilters),
        ),
      ],
    );
  }

  Widget _buildBody(AvatarProvider provider) {
    final size = MediaQuery.sizeOf(context);
    final stageHeight = (size.shortestSide * 0.46).clamp(190.0, 300.0);
    final look = PlushLook.resolve(
      provider.baseConfig,
      provider.previewEquipped,
    );
    final authUser = context.watch<AuthProvider>().user;
    final level = authUser?.level ?? 1;
    final coins = authUser?.points ?? 0;
    final animationsEnabled = authUser?.settings.animationsEnabled ?? true;
    final categories = _categories
        .where((c) => AvatarCatalogNew.byCategory(c).isNotEmpty)
        .toList();
    final counts = {
      for (final c in categories)
        c: AvatarCatalogNew.countFor(c, provider.previewGender),
    };
    final items = provider.categoryItems;
    final animation = provider.animating
        ? provider.currentAnimation
        : AvatarAnimation.idle;

    return CustomScrollView(
      controller: _itemsScrollController,
      slivers: [
        if (_showSearchBar)
          SliverToBoxAdapter(child: _buildSearchBar(provider)),
        if (_showFilters) SliverToBoxAdapter(child: _buildFilters(provider)),
        SliverToBoxAdapter(
          child: StudioStage(
            look: look,
            name: provider.baseConfig.name,
            height: stageHeight,
            expression: expressionForAnimation(animation),
            pose: poseForAnimation(animation),
            animate: animationsEnabled,
            onTapAvatar: () => _playAnimation(provider, AvatarAnimation.wave),
            onChangeBase: () => _showBaseSheet(provider),
          ),
        ),
        SliverToBoxAdapter(child: AvatarStudioWalletBanner(coins: coins)),
        SliverToBoxAdapter(child: _buildToolbar(provider, items.length)),
        SliverToBoxAdapter(
          child: StudioRail(
            categories: categories,
            selected: provider.selectedCategory,
            counts: counts,
            onSelect: provider.selectCategory,
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: _buildEmpty())
        else
          StudioShelfSliver(
            items: items,
            equippedIds: _equippedIds(provider.previewEquipped),
            ownedIds: {
              for (final item in items)
                if (provider.isOwned(item.assetId)) item.assetId,
            },
            level: level,
            coinBalance: coins,
            onSelect: (item) => _selectItem(provider, item),
          ),
      ],
    );
  }

  Widget _buildSearchBar(AvatarProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: provider.setSearchQuery,
        style: const TextStyle(
          fontFamily: KidTokens.fontBody,
          color: KidTokens.midnight,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Search clothes, hair, pets...',
          hintStyle: const TextStyle(color: KidTokens.inkMuted),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: KidTokens.inkMuted,
            size: 20,
          ),
          suffixIcon: _searchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: KidTokens.inkMuted,
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                    setState(() {});
                  },
                ),
          filled: true,
          fillColor: KidTokens.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: KidTokens.cloud300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: KidTokens.cloud300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: KidTokens.sky, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(AvatarProvider provider) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final flag in AvatarFilterFlag.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilterChip(
                label: Text(_filterLabel(flag)),
                selected: provider.activeFilters.contains(flag),
                onSelected: (_) => provider.toggleFilter(flag),
                backgroundColor: KidTokens.card,
                selectedColor: KidTokens.surfaceSky,
                side: BorderSide(
                  color: provider.activeFilters.contains(flag)
                      ? KidTokens.sky
                      : KidTokens.cloud300,
                ),
                labelStyle: const TextStyle(
                  fontFamily: KidTokens.fontBody,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: KidTokens.midnight,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildToolbar(AvatarProvider provider, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 2),
      child: Row(
        children: [
          Text(
            '$count items',
            style: const TextStyle(
              fontFamily: KidTokens.fontBody,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: KidTokens.inkMuted,
            ),
          ),
          const Spacer(),
          PopupMenuButton<AvatarSortMode>(
            initialValue: provider.sortMode,
            onSelected: provider.setSortMode,
            color: KidTokens.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            itemBuilder: (context) => [
              for (final mode in AvatarSortMode.values)
                PopupMenuItem(
                  value: mode,
                  child: Text(
                    _sortLabel(mode),
                    style: const TextStyle(
                      fontFamily: KidTokens.fontBody,
                      fontSize: 13,
                      color: KidTokens.midnight,
                    ),
                  ),
                ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: KidTokens.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: KidTokens.cloud300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.sort_rounded,
                    size: 15,
                    color: KidTokens.inkMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _sortLabel(provider.sortMode),
                    style: const TextStyle(
                      fontFamily: KidTokens.fontBody,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: KidTokens.midnight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveBar(AvatarProvider provider) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: KidTokens.card,
        border: Border(top: BorderSide(color: KidTokens.cloud300)),
      ),
      child: Row(
        children: [
          if (provider.hasUnsavedChanges)
            TextButton(
              onPressed: () => _confirmDiscard(provider),
              style: TextButton.styleFrom(
                foregroundColor: KidTokens.coral700,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text(
                'Discard',
                style: TextStyle(
                  fontFamily: KidTokens.fontBody,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          const Spacer(),
          Flexible(
            child: Text(
              '${_equippedCount(provider.previewEquipped)} items on',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: KidTokens.inkMuted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: provider.loading ? null : _saveAvatar,
              style: ElevatedButton.styleFrom(
                backgroundColor: KidTokens.midnight,
                foregroundColor: KidTokens.white,
                disabledBackgroundColor: KidTokens.cloud300,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(23),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
              child: provider.loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: KidTokens.white,
                      ),
                    )
                  : const Text(
                      'Save look',
                      style: TextStyle(
                        fontFamily: KidTokens.fontDisplay,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: KidTokens.sky),
          SizedBox(height: 16),
          Text(
            'Opening your studio...',
            style: TextStyle(
              fontFamily: KidTokens.fontBody,
              color: KidTokens.inkMuted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checkroom_rounded, size: 44, color: KidTokens.cloud300),
            SizedBox(height: 12),
            Text(
              'Nothing here matches. Try another category or clear the filters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: 13,
                color: KidTokens.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(AvatarProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: KidTokens.coral,
            ),
            const SizedBox(height: 12),
            Text(
              provider.error ?? 'The studio could not open.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: KidTokens.fontBody,
                fontSize: 13,
                color: KidTokens.inkMuted,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                provider.clearError();
                setState(() => _loadFuture = provider.loadInitialData());
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: KidTokens.midnight,
                foregroundColor: KidTokens.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBaseSheet(AvatarProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: KidTokens.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: KidTokens.cloud300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Choose your buddy',
                  style: TextStyle(
                    fontFamily: KidTokens.fontDisplay,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: KidTokens.midnight,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 152,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: BaseAvatars.all.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final base = BaseAvatars.all[index];
                      final selected = provider.previewBaseAvatar == base.id;
                      return Semantics(
                        selected: selected,
                        button: true,
                        label: base.name,
                        child: InkWell(
                          onTap: () {
                            provider.selectBaseAvatar(base.id);
                            Navigator.pop(sheetContext);
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 92,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: KidTokens.background,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? KidTokens.marigold
                                    : KidTokens.cloud300,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: PlushAvatarView(
                                    look: PlushLook.resolve(
                                      base,
                                      EquippedItems(),
                                    ),
                                    size: 84,
                                    focus: PlushFocus.head,
                                    animate: false,
                                  ),
                                ),
                                Text(
                                  base.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: KidTokens.fontBody,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: KidTokens.midnight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _selectItem(AvatarProvider provider, AvatarItem item) {
    if (item.category.canonical == AvatarItemCategory.pose) {
      _playAnimation(provider, _poseAnimation(item.assetId));
      return;
    }
    provider.equipItem(item);
  }

  void _playAnimation(AvatarProvider provider, AvatarAnimation animation) {
    provider.playAnimation(animation);
    _scheduleAnimationEnd(provider);
  }

  void _scheduleAnimationEnd(AvatarProvider provider) {
    _animationTimer?.cancel();
    _animationTimer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      provider.onAnimationComplete();
      if (provider.animating) _scheduleAnimationEnd(provider);
    });
  }

  AvatarAnimation _poseAnimation(String assetId) {
    switch (assetId) {
      case 'pose_dance':
        return AvatarAnimation.dance;
      case 'pose_victory':
        return AvatarAnimation.victory;
      case 'pose_peace':
        return AvatarAnimation.wave;
      default:
        return AvatarAnimation.celebrate;
    }
  }

  Set<String> _equippedIds(EquippedItems e) => e.assetIds;

  int _equippedCount(EquippedItems e) => e.assetIds.length;

  void _confirmDiscard(AvatarProvider provider) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: KidTokens.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Discard changes?',
          style: TextStyle(
            fontFamily: KidTokens.fontDisplay,
            fontSize: 17,
            color: KidTokens.midnight,
          ),
        ),
        content: const Text(
          'Your unsaved look will be lost.',
          style: TextStyle(
            fontFamily: KidTokens.fontBody,
            fontSize: 13,
            color: KidTokens.inkMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Keep editing',
              style: TextStyle(color: KidTokens.inkMuted),
            ),
          ),
          TextButton(
            onPressed: () {
              provider.resetToEquipped();
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'Discard',
              style: TextStyle(color: KidTokens.coral700),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBack() {
    final provider = context.read<AvatarProvider>();
    if (!provider.hasUnsavedChanges) {
      if (widget.onComplete != null) {
        widget.onComplete!();
      } else {
        Navigator.pop(context);
      }
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: KidTokens.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Unsaved changes',
          style: TextStyle(
            fontFamily: KidTokens.fontDisplay,
            fontSize: 17,
            color: KidTokens.midnight,
          ),
        ),
        content: const Text(
          'Save this look before you leave?',
          style: TextStyle(
            fontFamily: KidTokens.fontBody,
            fontSize: 13,
            color: KidTokens.inkMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: const Text(
              'Leave',
              style: TextStyle(color: KidTokens.coral700),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _saveAvatar();
            },
            child: const Text(
              'Save and leave',
              style: TextStyle(color: KidTokens.sky700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAvatar() async {
    final provider = context.read<AvatarProvider>();
    final success = await provider.saveAvatar();
    if (!mounted) return;
    if (success) {
      if (widget.onComplete != null) {
        widget.onComplete!();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Look saved'),
          backgroundColor: KidTokens.midnight,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(provider.error ?? 'Could not save the look. Try again.'),
        backgroundColor: KidTokens.coral700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  String _filterLabel(AvatarFilterFlag flag) {
    switch (flag) {
      case AvatarFilterFlag.owned:
        return 'Owned';
      case AvatarFilterFlag.locked:
        return 'Locked';
      case AvatarFilterFlag.premium:
        return 'Premium';
      case AvatarFilterFlag.seasonal:
        return 'Seasonal';
      case AvatarFilterFlag.limitedEdition:
        return 'Limited';
      case AvatarFilterFlag.new_:
        return 'New';
    }
  }

  String _sortLabel(AvatarSortMode mode) {
    switch (mode) {
      case AvatarSortMode.newest:
        return 'Newest';
      case AvatarSortMode.oldest:
        return 'Oldest';
      case AvatarSortMode.priceAsc:
        return 'Price up';
      case AvatarSortMode.priceDesc:
        return 'Price down';
      case AvatarSortMode.nameAZ:
        return 'A-Z';
      case AvatarSortMode.nameZA:
        return 'Z-A';
      case AvatarSortMode.rarity:
        return 'Rarity';
    }
  }
}

/// Coin balance + clarity banner shown in the Avatar Studio.
class AvatarStudioWalletBanner extends StatelessWidget {
  const AvatarStudioWalletBanner({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(KidTokens.space3),
        decoration: BoxDecoration(
          color: KidTokens.surfaceMarigold,
          borderRadius: BorderRadius.circular(KidTokens.radiusLg),
          border: Border.all(color: KidTokens.marigold.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KidTokens.space2,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: KidTokens.card,
                    borderRadius: BorderRadius.circular(KidTokens.radiusFull),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.monetization_on_rounded,
                        size: 16,
                        color: KidTokens.marigold700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$coins coins',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: KidTokens.marigold700,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KidTokens.space2),
            Text(
              'Earn coins by completing quests and keeping your streak!',
              style: theme.textTheme.bodySmall?.copyWith(
                color: KidTokens.midnight,
                fontWeight: FontWeight.w700,
                height: KidTokens.lineHeightNormal,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Free starter items are yours. Tap any item to try it on!',
              style: theme.textTheme.labelSmall?.copyWith(
                color: KidTokens.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
