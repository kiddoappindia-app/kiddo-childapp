import 'package:flutter/material.dart';
import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/virtual_home.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_loading.dart';
import 'package:kiddo_shared/services/logger.dart';

class VirtualHomeScreen extends StatefulWidget {
  const VirtualHomeScreen({super.key});

  @override
  State<VirtualHomeScreen> createState() => _VirtualHomeScreenState();
}

class _VirtualHomeScreenState extends State<VirtualHomeScreen> {
  final ApiClient _api = ApiClient();
  VirtualHome? _home;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  Future<void> _loadHome() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final resp = await _api.get(Endpoints.virtualHome);
      final data = ApiService.unwrap(resp);
      if (!mounted) return;
      setState(() {
        _home = data is Map
            ? VirtualHome.fromJson(Map<String, dynamic>.from(data))
            : null;
        _loading = false;
      });
    } catch (e) {
      Logger.error('Failed to load home: $e');
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_home?.name ?? 'My Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showStats,
          ),
        ],
      ),
      body: _loading
          ? const ShadcnLoading(message: 'Loading home...')
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.home_work_outlined,
                      size: 48,
                      color: KidTokens.inkMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load your home.\n$_error',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadHome,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : _home == null
          ? _buildEmptyState()
          : _buildHomeView(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Ã°Å¸ÂÂ ', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'No home yet!',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete tasks to build your home!',
            style: TextStyle(color: KidTokens.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeView() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                KidTokens.midnight,
                KidTokens.midnight.withValues(alpha: 0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _homeStat('Ã°Å¸ÂÂ ', '${_home!.rooms.length}', 'Rooms'),
              _homeStat('Ã°Å¸Âªâ€˜', '${_home!.totalFurniture}', 'Furniture'),
              _homeStat('Ã¢Â­Â', '${_home!.totalDecorations}', 'Decorations'),
              _homeStat('Ã°Å¸â€œÅ ', '${_home!.styleScore}', 'Style'),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: _home!.rooms.length,
            itemBuilder: (ctx, i) => _buildRoomCard(_home!.rooms[i]),
          ),
        ),
      ],
    );
  }

  Widget _homeStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        Text(
          value,
          style: const TextStyle(
            color: KidTokens.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: KidTokens.white.withValues(alpha: 0.7),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildRoomCard(Room room) {
    return ShadcnCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(room.typeEmoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        room.typeName,
                        style: TextStyle(
                          fontSize: 12,
                          color: KidTokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!room.unlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: KidTokens.marigold700,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Ã°Å¸â€â€™',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
            if (room.unlocked) ...[
              const Divider(),
              if (room.furniturePlacements.isNotEmpty)
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: room.furniturePlacements
                      .map(
                        (f) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: KidTokens.midnight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${f.slotEmoji} ${f.slotName}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      )
                      .toList(),
                )
              else
                Text(
                  'No furniture yet',
                  style: TextStyle(color: KidTokens.inkMuted, fontSize: 12),
                ),
            ],
            if (!room.unlocked)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Unlock: ${room.unlockRequirement ?? "Complete more tasks"}',
                  style: TextStyle(color: KidTokens.marigold700, fontSize: 11),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showStats() {
    if (_home == null) return;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Home Stats',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _statRow('Total Rooms', '${_home!.rooms.length}'),
            _statRow(
              'Unlocked Rooms',
              '${_home!.rooms.where((r) => r.unlocked).length}',
            ),
            _statRow('Total Furniture', '${_home!.totalFurniture}'),
            _statRow('Total Decorations', '${_home!.totalDecorations}'),
            _statRow('Style Score', '${_home!.styleScore}'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
