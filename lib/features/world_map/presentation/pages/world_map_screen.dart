import 'package:flutter/material.dart';
import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';
import 'package:kiddo_shared/models/world_map.dart';
import 'package:kiddo_shared/theme/app_spacing.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_shared/widgets/shadcn_card.dart';
import 'package:kiddo_shared/widgets/shadcn_loading.dart';
import 'package:kiddo_shared/services/logger.dart';

class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key});

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  final ApiClient _api = ApiClient();
  List<WorldArea> _areas = [];
  WorldProgress? _progress;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWorld();
  }

  Future<void> _loadWorld() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final areasResp = await _api.get(Endpoints.worldAreas);
      final progressResp = await _api.get(Endpoints.worldProgress);
      if (!mounted) return;
      final areasData = ApiService.unwrap(areasResp);
      final progressData = ApiService.unwrap(progressResp);
      final areaList = areasData is List
          ? areasData
          : areasData is Map && areasData['areas'] is List
          ? areasData['areas'] as List
          : const [];
      setState(() {
        _areas = areaList
            .whereType<Map>()
            .map((a) => WorldArea.fromJson(Map<String, dynamic>.from(a)))
            .toList();
        _progress = progressData is Map
            ? WorldProgress.fromJson(Map<String, dynamic>.from(progressData))
            : null;
        _loading = false;
      });
    } catch (e) {
      Logger.error('Failed to load world: $e');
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
        title: const Text('World Map'),
        actions: [
          if (_progress != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  'XP: ${_progress!.totalXp}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const ShadcnLoading(message: 'Loading world...')
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.public_off_rounded,
                      size: 48,
                      color: KidTokens.inkMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load the world map.\n$_error',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadWorld,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadWorld,
              child: GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: _areas.length,
                itemBuilder: (ctx, i) => _buildAreaCard(_areas[i]),
              ),
            ),
    );
  }

  Widget _buildAreaCard(WorldArea area) {
    final unlocked = _progress?.unlockedAreas.contains(area.id) ?? false;
    return GestureDetector(
      onTap: unlocked ? () => _exploreArea(area) : null,
      child: ShadcnCard(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: unlocked
                ? LinearGradient(
                    colors: [
                      KidTokens.midnight.withValues(alpha: 0.8),
                      KidTokens.midnight.withValues(alpha: 0.5),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: unlocked ? null : KidTokens.cloud200,
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                area.typeEmoji,
                style: TextStyle(
                  fontSize: 40,
                  color: unlocked ? null : KidTokens.inkMuted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                area.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: unlocked ? KidTokens.white : KidTokens.inkMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              if (unlocked)
                Text(
                  '${area.collectedCollectibles}/${area.totalCollectibles}',
                  style: TextStyle(
                    fontSize: 12,
                    color: KidTokens.white.withValues(alpha: 0.7),
                  ),
                )
              else
                Column(
                  children: [
                    const Icon(
                      Icons.lock,
                      size: 16,
                      color: KidTokens.marigold700,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      area.unlockRequirementText,
                      style: TextStyle(
                        fontSize: 10,
                        color: KidTokens.marigold700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _exploreArea(WorldArea area) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        expand: false,
        builder: (ctx, scrollController) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: KidTokens.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                '${area.typeEmoji} ${area.name}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                area.description,
                style: TextStyle(color: KidTokens.inkMuted),
              ),
              const SizedBox(height: 16),
              if (area.npcs.isNotEmpty) ...[
                const Text(
                  'Characters',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...area.npcs.map(
                  (npc) => ListTile(
                    leading: Text(
                      npc.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(npc.name),
                    subtitle: Text(
                      npc.greeting,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (area.collectibles.isNotEmpty) ...[
                const Text(
                  'Collectibles',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: area.collectibles
                      .map(
                        (c) => Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                _progress?.collectedItems.contains(c.id) == true
                                ? KidTokens.midnight.withValues(alpha: 0.2)
                                : KidTokens.cloud200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Text(
                                c.emoji,
                                style: const TextStyle(fontSize: 24),
                              ),
                              Text(
                                c.name,
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
