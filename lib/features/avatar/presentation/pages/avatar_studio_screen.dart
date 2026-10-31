import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_studio_provider.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/avatar_body.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';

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
  bool _showBaseSelector = false;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _categoryScrollController = ScrollController();
  final ScrollController _itemsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Deferred: loadInitialData() notifies its listeners synchronously, which
    // is illegal while this route is still building (it produced repeated
    // "setState() or markNeedsBuild() called during build" exceptions).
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
    _searchController.dispose();
    _categoryScrollController.dispose();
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
    return Scaffold(
      backgroundColor: KidTokens.midnight900,
      appBar: _buildAppBar(),
      body: FutureBuilder(
        future: _loadFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoadingState();
          }
          return _buildBody(context);
        },
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: KidTokens.midnight900.withValues(alpha: 0),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: KidTokens.white),
        onPressed: () {
          _handleBack();
        },
      ),
      title: const Text(
        'Avatar Studio',
        style: TextStyle(
          fontFamily: KidTokens.fontDisplay,
          color: KidTokens.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      actions: [
        // Wallet placeholder
        Container(
          margin: const EdgeInsets.only(right: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: KidTokens.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.monetization_on, size: 16, color: KidTokens.marigold),
              const SizedBox(width: 4),
              Text(
                '---',
                style: TextStyle(
                  fontFamily: KidTokens.fontDisplay,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: KidTokens.marigold.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.settings_rounded,
            color: KidTokens.white.withValues(alpha: 0.7),
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: KidTokens.sky),
          const SizedBox(height: 16),
          Text(
            'Loading Avatar Studio...',
            style: TextStyle(
              fontFamily: KidTokens.fontBody,
              color: KidTokens.white.withValues(alpha: 0.5),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final provider = context.watch<AvatarProvider>();

    if (provider.error != null && !provider.initialLoadDone) {
      return _buildErrorState(provider);
    }

    return Column(
      children: [
        // Search bar (togglable)
        if (_showSearchBar) _buildSearchBar(context),

        // Filter chips (togglable)
        if (_showFilters) _buildFilterChips(context),

        // Avatar preview
        _buildPreviewSection(context, provider),

        // Category tabs + sort
        _buildCategoryBar(context, provider),

        // Items grid
        Expanded(child: _buildItemsGrid(context, provider)),
      ],
    );
  }

  Widget _buildErrorState(AvatarProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: KidTokens.coral.withValues(alpha: 0.6),
            ),
            const SizedBox(height: 16),
            Text(
              provider.error ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: KidTokens.fontBody,
                color: KidTokens.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                provider.clearError();
                setState(() {
                  _loadFuture = provider.loadInitialData();
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: KidTokens.sky,
                foregroundColor: KidTokens.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: _searchController,
        onChanged: (v) => context.read<AvatarProvider>().setSearchQuery(v),
        style: const TextStyle(
          fontFamily: KidTokens.fontBody,
          color: KidTokens.white,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          hintText: 'Search items...',
          hintStyle: TextStyle(color: KidTokens.white.withValues(alpha: 0.3)),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: KidTokens.white.withValues(alpha: 0.4),
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.clear_rounded,
                    color: KidTokens.white.withValues(alpha: 0.4),
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    context.read<AvatarProvider>().setSearchQuery('');
                  },
                )
              : null,
          filled: true,
          fillColor: KidTokens.white.withValues(alpha: 0.08),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final filters = AvatarFilterFlag.values;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Filters',
                style: TextStyle(
                  fontFamily: KidTokens.fontDisplay,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: KidTokens.white.withValues(alpha: 0.5),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => provider.clearFilters(),
                child: Text(
                  'Clear all',
                  style: TextStyle(
                    fontFamily: KidTokens.fontBody,
                    fontSize: 11,
                    color: KidTokens.sky,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final flag = filters[index];
                final isActive = provider.activeFilters.contains(flag);
                return _FilterChip(
                  label: _filterLabel(flag),
                  isActive: isActive,
                  onTap: () => provider.toggleFilter(flag),
                );
              },
            ),
          ),
        ],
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

  Widget _buildPreviewSection(BuildContext context, AvatarProvider provider) {
    final size = MediaQuery.sizeOf(context);

    return Container(
      height: size.shortestSide * 0.45,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            KidTokens.sky.withValues(alpha: 0.12),
            KidTokens.midnight900.withValues(alpha: 0),
          ],
          radius: 0.9,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Consumer<AvatarProvider>(
            builder: (context, p, _) {
              return GestureDetector(
                onTap: () => provider.playAnimation(AvatarAnimation.happy),
                child: ModularAvatar(
                  size: size.shortestSide * 0.42,
                  animate: true,
                ),
              );
            },
          ),
          // Base avatar selector
          Positioned(
            bottom: 8,
            child: GestureDetector(
              onTap: () =>
                  setState(() => _showBaseSelector = !_showBaseSelector),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: KidTokens.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 14,
                      color: KidTokens.white.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      provider.baseConfig.name,
                      style: const TextStyle(
                        fontFamily: KidTokens.fontDisplay,
                        fontSize: 12,
                        color: KidTokens.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Base selector panel
          if (_showBaseSelector)
            Positioned(bottom: 56, child: _buildBaseSelector(provider, size)),
        ],
      ),
    );
  }

  Widget _buildBaseSelector(AvatarProvider provider, Size size) {
    return Container(
      width: size.width * 0.85,
      height: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KidTokens.midnight700,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KidTokens.sky.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Base Avatar',
            style: TextStyle(
              fontFamily: KidTokens.fontDisplay,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: KidTokens.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: BaseAvatars.byGender(provider.previewGender).map((
                base,
              ) {
                final isSelected = provider.previewBaseAvatar == base.id;
                return GestureDetector(
                  onTap: () {
                    provider.selectBaseAvatar(base.id);
                    setState(() => _showBaseSelector = false);
                  },
                  child: Container(
                    width: 76,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? KidTokens.sky
                          : KidTokens.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: KidTokens.sky100, width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: base.skinColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          base.name,
                          style: TextStyle(
                            fontFamily: KidTokens.fontBody,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? KidTokens.white
                                : KidTokens.white.withValues(alpha: 0.5),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(BuildContext context, AvatarProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      color: KidTokens.midnight700,
      child: Column(
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              controller: _categoryScrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _allCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (context, index) {
                final cat = _allCategories[index];
                final isSelected = provider.selectedCategory == cat;
                return GestureDetector(
                  onTap: () => provider.selectCategory(cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? KidTokens.sky
                          : KidTokens.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          cat.icon,
                          size: 14,
                          color: isSelected
                              ? KidTokens.white
                              : KidTokens.white.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          cat.label,
                          style: TextStyle(
                            fontFamily: KidTokens.fontBody,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? KidTokens.white
                                : KidTokens.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Sort & action row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                _buildIconBtn(Icons.search_rounded, 'Search', () {
                  setState(() => _showSearchBar = !_showSearchBar);
                }, _showSearchBar),
                const SizedBox(width: 8),
                _buildIconBtn(Icons.filter_list_rounded, 'Filter', () {
                  setState(() => _showFilters = !_showFilters);
                }, _showFilters),
                const Spacer(),
                _buildSortDropdown(context, provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBtn(
    IconData icon,
    String tooltip,
    VoidCallback onTap,
    bool active,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: active
              ? KidTokens.sky.withValues(alpha: 0.3)
              : KidTokens.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: active
              ? KidTokens.sky
              : KidTokens.white.withValues(alpha: 0.6),
        ),
      ),
    );
  }

  Widget _buildSortDropdown(BuildContext context, AvatarProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: KidTokens.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<AvatarSortMode>(
          value: provider.sortMode,
          dropdownColor: KidTokens.midnight700,
          icon: Icon(
            Icons.expand_more,
            size: 16,
            color: KidTokens.white.withValues(alpha: 0.5),
          ),
          style: const TextStyle(
            fontFamily: KidTokens.fontBody,
            fontSize: 11,
            color: KidTokens.white,
          ),
          items: AvatarSortMode.values.map((mode) {
            return DropdownMenuItem(
              value: mode,
              child: Text(
                _sortLabel(mode),
                style: const TextStyle(fontSize: 11),
              ),
            );
          }).toList(),
          onChanged: (mode) {
            if (mode != null) provider.setSortMode(mode);
          },
        ),
      ),
    );
  }

  String _sortLabel(AvatarSortMode mode) {
    switch (mode) {
      case AvatarSortMode.newest:
        return 'Newest';
      case AvatarSortMode.oldest:
        return 'Oldest';
      case AvatarSortMode.priceAsc:
        return 'Price \u2191';
      case AvatarSortMode.priceDesc:
        return 'Price \u2193';
      case AvatarSortMode.nameAZ:
        return 'A-Z';
      case AvatarSortMode.nameZA:
        return 'Z-A';
      case AvatarSortMode.rarity:
        return 'Rarity';
    }
  }

  Widget _buildItemsGrid(BuildContext context, AvatarProvider provider) {
    final items = provider.categoryItems;

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_rounded,
              size: 40,
              color: KidTokens.white.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 12),
            Text(
              _searchController.text.isNotEmpty ||
                      provider.activeFilters.isNotEmpty
                  ? 'No items match your search'
                  : 'No items available',
              style: TextStyle(
                fontFamily: KidTokens.fontBody,
                color: KidTokens.white.withValues(alpha: 0.35),
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      controller: _itemsScrollController,
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.shortestSide > 600 ? 6 : 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.75,
      ),
      itemCount: items.length + (provider.hasMoreItems ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= items.length) {
          return Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: KidTokens.white.withValues(alpha: 0.3),
              ),
            ),
          );
        }
        return _ItemCard(item: items[index]);
      },
    );
  }

  Widget _buildBottomBar() {
    return Consumer<AvatarProvider>(
      builder: (context, provider, _) {
        return Container(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).padding.bottom + 12,
          ),
          decoration: const BoxDecoration(
            color: KidTokens.midnight700,
            border: Border(
              top: BorderSide(color: KidTokens.midnight700, width: 1),
            ),
          ),
          child: Row(
            children: [
              // Reset button
              if (provider.hasUnsavedChanges)
                SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: KidTokens.midnight700,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          title: const Text(
                            'Discard changes?',
                            style: TextStyle(
                              color: KidTokens.white,
                              fontFamily: KidTokens.fontDisplay,
                              fontSize: 16,
                            ),
                          ),
                          content: Text(
                            'Your unsaved changes will be lost.',
                            style: TextStyle(
                              color: KidTokens.white.withValues(alpha: 0.6),
                              fontFamily: KidTokens.fontBody,
                              fontSize: 13,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(
                                'Keep Editing',
                                style: TextStyle(
                                  color: KidTokens.white.withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                provider.resetToEquipped();
                                Navigator.pop(ctx);
                              },
                              child: const Text(
                                'Discard',
                                style: TextStyle(color: KidTokens.coral),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: KidTokens.white.withValues(alpha: 0.6),
                      side: BorderSide(
                        color: KidTokens.white.withValues(alpha: 0.15),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                    icon: const Icon(Icons.undo_rounded, size: 18),
                    label: const Text(
                      'Reset',
                      style: TextStyle(
                        fontFamily: KidTokens.fontDisplay,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              // Equipped count
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_equippedCount(provider)} Equipped',
                    style: TextStyle(
                      fontFamily: KidTokens.fontBody,
                      fontSize: 10,
                      color: KidTokens.white.withValues(alpha: 0.4),
                    ),
                  ),
                  Text(
                    provider.baseConfig.name,
                    style: const TextStyle(
                      fontFamily: KidTokens.fontDisplay,
                      fontSize: 13,
                      color: KidTokens.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              // Save button
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: provider.loading ? null : _saveAvatar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KidTokens.sky,
                    foregroundColor: KidTokens.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 28),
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
                          'SAVE',
                          style: TextStyle(
                            fontFamily: KidTokens.fontDisplay,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int _equippedCount(AvatarProvider provider) {
    final e = provider.previewEquipped;
    return [
      e.hair,
      e.eyes,
      e.eyebrows,
      e.mouth,
      e.shirt,
      e.pants,
      e.shoes,
      e.hat,
      e.glasses,
      e.backpack,
      e.accessory,
      e.pet,
      e.animation,
    ].where((s) => s.isNotEmpty).length;
  }

  void _handleBack() {
    final provider = context.read<AvatarProvider>();
    if (provider.hasUnsavedChanges) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: KidTokens.midnight700,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Unsaved changes',
            style: TextStyle(
              color: KidTokens.white,
              fontFamily: KidTokens.fontDisplay,
              fontSize: 16,
            ),
          ),
          content: Text(
            'You have unsaved changes. Do you want to save before leaving?',
            style: TextStyle(
              color: KidTokens.white.withValues(alpha: 0.6),
              fontFamily: KidTokens.fontBody,
              fontSize: 13,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text(
                'Leave without saving',
                style: TextStyle(color: KidTokens.coral),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _saveAvatar();
              },
              child: const Text(
                'Save & Leave',
                style: TextStyle(color: KidTokens.sky),
              ),
            ),
          ],
        ),
      );
    } else {
      if (widget.onComplete != null) {
        widget.onComplete!();
      } else {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _saveAvatar() async {
    final provider = context.read<AvatarProvider>();
    final success = await provider.saveAvatar();
    if (!mounted) return;
    if (success) {
      if (widget.onComplete != null) {
        widget.onComplete!();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Avatar saved!'),
            backgroundColor: KidTokens.sky,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to save'),
          backgroundColor: KidTokens.coral,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  static const _allCategories = [
    AvatarItemCategory.hair,
    AvatarItemCategory.eyes,
    AvatarItemCategory.eyebrows,
    AvatarItemCategory.nose,
    AvatarItemCategory.mouth,
    AvatarItemCategory.skin,
    AvatarItemCategory.shirt,
    AvatarItemCategory.pants,
    AvatarItemCategory.shoes,
    AvatarItemCategory.hat,
    AvatarItemCategory.glasses,
    AvatarItemCategory.backpack,
    AvatarItemCategory.accessory,
    AvatarItemCategory.pet,
    AvatarItemCategory.animation,
    AvatarItemCategory.frame,
    AvatarItemCategory.background,
  ];
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? KidTokens.sky.withValues(alpha: 0.25)
              : KidTokens.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? KidTokens.sky.withValues(alpha: 0.5)
                : KidTokens.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: KidTokens.fontBody,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isActive
                ? KidTokens.sky100
                : KidTokens.white.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final AvatarItem item;

  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final isCurrentlyEquipped = provider.isEquipped(item);
    final owned = provider.isOwned(item.assetId) || item.coinCost == 0;
    final locked =
        item.unlockLevel >
        (provider.avatar?.equippedItems.hair.isEmpty ?? false ? 1 : 1);

    return GestureDetector(
      onTap: () {
        if (!locked) {
          provider.equipItem(item);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isCurrentlyEquipped
              ? KidTokens.sky.withValues(alpha: 0.2)
              : KidTokens.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: isCurrentlyEquipped
              ? Border.all(color: KidTokens.sky, width: 2)
              : Border.all(color: KidTokens.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Thumbnail
            _buildThumbnail(context, 32),
            const SizedBox(height: 4),
            // Item name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                item.name,
                style: TextStyle(
                  fontFamily: KidTokens.fontBody,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: isCurrentlyEquipped
                      ? KidTokens.white
                      : locked
                      ? KidTokens.white.withValues(alpha: 0.2)
                      : KidTokens.white.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            // Badges
            _buildBadges(
              owned,
              locked,
              item.premium,
              item.seasonal,
              item.limitedEdition,
              item.coinCost,
              isCurrentlyEquipped,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context, double size) {
    switch (item.category) {
      case AvatarItemCategory.hair:
        return Container(
          width: size,
          height: size * 0.5,
          decoration: BoxDecoration(
            color: KidTokens.midnight900,
            borderRadius: BorderRadius.circular(size * 0.3),
          ),
        );
      case AvatarItemCategory.eyes:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: const BoxDecoration(
                color: KidTokens.white,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: size * 0.3,
              height: size * 0.3,
              decoration: const BoxDecoration(
                color: KidTokens.white,
                shape: BoxShape.circle,
              ),
            ),
          ],
        );
      case AvatarItemCategory.eyebrows:
        return Container(
          width: size * 0.7,
          height: size * 0.08,
          decoration: BoxDecoration(
            color: KidTokens.marigold700,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      case AvatarItemCategory.mouth:
        return Container(
          width: size * 0.4,
          height: size * 0.15,
          decoration: BoxDecoration(
            color: KidTokens.coral,
            borderRadius: BorderRadius.circular(size * 0.1),
          ),
        );
      case AvatarItemCategory.skin:
        return Container(
          width: size * 0.6,
          height: size * 0.6,
          decoration: const BoxDecoration(
            color: KidTokens.marigold100,
            shape: BoxShape.circle,
          ),
        );
      case AvatarItemCategory.nose:
        return Container(
          width: size * 0.2,
          height: size * 0.25,
          decoration: BoxDecoration(
            color: KidTokens.marigold100,
            borderRadius: BorderRadius.circular(size * 0.1),
          ),
        );
      case AvatarItemCategory.shirt:
      case AvatarItemCategory.top:
        return Container(
          width: size * 0.8,
          height: size * 0.7,
          decoration: BoxDecoration(
            color: KidTokens.sky,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(size * 0.2),
            ),
          ),
        );
      case AvatarItemCategory.pants:
      case AvatarItemCategory.bottom:
        return Container(
          width: size * 0.8,
          height: size * 0.6,
          decoration: BoxDecoration(
            color: KidTokens.sky700,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      case AvatarItemCategory.shoes:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size * 0.35,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: KidTokens.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: size * 0.35,
              height: size * 0.2,
              decoration: BoxDecoration(
                color: KidTokens.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        );
      case AvatarItemCategory.hat:
        return Container(
          width: size,
          height: size * 0.5,
          decoration: BoxDecoration(
            color: KidTokens.sky700,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(size * 0.3),
            ),
          ),
        );
      case AvatarItemCategory.glasses:
        return Icon(
          Icons.wb_sunny_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.pet:
        return Icon(
          Icons.pets_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.backpack:
      case AvatarItemCategory.back:
        return Icon(
          Icons.backpack_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.accessory:
      case AvatarItemCategory.necklace:
      case AvatarItemCategory.watch:
      case AvatarItemCategory.hand:
        return Icon(
          Icons.watch_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.animation:
      case AvatarItemCategory.effect:
        return Icon(
          Icons.auto_awesome_rounded,
          size: size * 0.6,
          color: KidTokens.marigold.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.frame:
        return Icon(
          Icons.filter_frames_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.background:
        return Icon(
          Icons.wallpaper_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
      case AvatarItemCategory.pose:
        return Icon(
          Icons.accessibility_new_rounded,
          size: size * 0.6,
          color: KidTokens.white.withValues(alpha: 0.6),
        );
    }
  }

  Widget _buildBadges(
    bool owned,
    bool locked,
    bool premium,
    bool seasonal,
    bool limited,
    int cost,
    bool equipped,
  ) {
    if (locked) {
      return Icon(
        Icons.lock_rounded,
        size: 12,
        color: KidTokens.white.withValues(alpha: 0.2),
      );
    }
    if (equipped) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: KidTokens.sky.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Icon(
          Icons.check_rounded,
          size: 10,
          color: KidTokens.white,
        ),
      );
    }
    if (!owned) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.monetization_on,
            size: 10,
            color: KidTokens.marigold.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 2),
          Text(
            '$cost',
            style: TextStyle(
              fontFamily: KidTokens.fontDisplay,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: KidTokens.marigold.withValues(alpha: 0.6),
            ),
          ),
        ],
      );
    }
    if (premium) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: KidTokens.marigold.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'PREMIUM',
          style: TextStyle(
            fontFamily: KidTokens.fontDisplay,
            fontSize: 6,
            fontWeight: FontWeight.w900,
            color: KidTokens.marigold.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    if (seasonal) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: KidTokens.sky.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'SEASONAL',
          style: TextStyle(
            fontFamily: KidTokens.fontDisplay,
            fontSize: 6,
            fontWeight: FontWeight.w900,
            color: KidTokens.sky.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    if (limited) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: KidTokens.coral.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'LIMITED',
          style: TextStyle(
            fontFamily: KidTokens.fontDisplay,
            fontSize: 6,
            fontWeight: FontWeight.w900,
            color: KidTokens.coral.withValues(alpha: 0.6),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
