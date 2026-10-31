import 'package:flutter/material.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_shared/models/pet_v2.dart';
import 'package:kiddo_shared/services/logger.dart';
import 'package:kiddo_shared/services/pet_engine_service.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class PetCareScreen extends StatefulWidget {
  const PetCareScreen({super.key});

  @override
  State<PetCareScreen> createState() => _PetCareScreenState();
}

class _PetCareScreenState extends State<PetCareScreen> {
  final PetEngineService _service = PetEngineService();
  List<PetV2> _pets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final pets = await _service.getMyPets();
      if (!mounted) return;
      _pets = pets;
    } catch (error) {
      Logger.error('Failed to load pets: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Pets')),
      body: _loading
          ? const QuestLoading(message: 'Checking on your petsâ€¦')
          : _pets.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(KidTokens.space4),
              children: const [
                QuestPageHeader(
                  eyebrow: 'Companions',
                  title: 'My Pets',
                  subtitle: 'Little friends who grow with you.',
                ),
                SizedBox(height: KidTokens.space5),
                QuestEmptyState(
                  icon: Icons.pets_rounded,
                  title: 'No pets yet',
                  message: 'Ask your parent to adopt a pet for you!',
                  color: KidTokens.leaf700,
                  background: KidTokens.surfaceLeaf,
                ),
              ],
            )
          : RefreshIndicator(
              onRefresh: _loadPets,
              child: ListView(
                padding: const EdgeInsets.all(KidTokens.space4),
                children: [
                  const QuestPageHeader(
                    eyebrow: 'Companions',
                    title: 'My Pets',
                    subtitle: 'Little friends who grow with you.',
                  ),
                  const SizedBox(height: KidTokens.space4),
                  ..._pets.map((pet) => _buildPetCard(pet)),
                ],
              ),
            ),
    );
  }

  Widget _buildPetCard(PetV2 pet) {
    return QuestSurface(
      margin: const EdgeInsets.only(bottom: KidTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  color: KidTokens.surfaceLeaf,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.pets_rounded,
                  color: KidTokens.leaf700,
                  size: 32,
                ),
              ),
              const SizedBox(width: KidTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pet.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: KidTokens.midnight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Level ${pet.level} Â· ${pet.moodLabel}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: KidTokens.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              QuestBadge(
                label: 'Stage ${pet.evolutionStage}',
                icon: Icons.auto_awesome_rounded,
                color: KidTokens.leaf700,
                background: KidTokens.surfaceLeaf,
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space3),
          _buildStatBar(
            'Health',
            Icons.favorite_rounded,
            pet.health,
            KidTokens.coral,
          ),
          _buildStatBar(
            'Happiness',
            Icons.sentiment_satisfied_rounded,
            pet.happiness,
            KidTokens.marigold,
          ),
          _buildStatBar(
            'Hunger',
            Icons.restaurant_rounded,
            pet.hunger,
            KidTokens.sky,
          ),
          _buildStatBar(
            'Energy',
            Icons.bolt_rounded,
            pet.energy,
            KidTokens.leaf,
          ),
          _buildStatBar(
            'Cleanliness',
            Icons.cleaning_services_rounded,
            pet.cleanliness,
            KidTokens.sky700,
          ),
          const SizedBox(height: KidTokens.space3),
          Row(
            children: [
              Expanded(
                child: _PetAction(
                  icon: Icons.restaurant_rounded,
                  label: 'Feed',
                  onTap: () => _doAction(pet, 'feed', 'fed'),
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _PetAction(
                  icon: Icons.sports_esports_rounded,
                  label: 'Play',
                  onTap: () => _doAction(pet, 'play', 'had fun'),
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _PetAction(
                  icon: Icons.bedtime_rounded,
                  label: 'Sleep',
                  onTap: () => _doAction(pet, 'sleep', 'is resting'),
                ),
              ),
              const SizedBox(width: KidTokens.space2),
              Expanded(
                child: _PetAction(
                  icon: Icons.cleaning_services_rounded,
                  label: 'Clean',
                  onTap: () => _doAction(pet, 'clean', 'is clean'),
                ),
              ),
            ],
          ),
          const SizedBox(height: KidTokens.space2),
          Row(
            children: [
              Expanded(
                child: Text(
                  'XP: ${pet.xp}/${pet.xpToNextLevel}',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
                ),
              ),
              Text(
                '${pet.totalInteractions} interactions',
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
              ),
            ],
          ),
          if (pet.skills.isNotEmpty) ...[
            const SizedBox(height: KidTokens.space2),
            Wrap(
              spacing: KidTokens.space1,
              runSpacing: KidTokens.space1,
              children: pet.skills
                  .map(
                    (skill) => QuestBadge(
                      label: skill,
                      icon: Icons.auto_awesome_rounded,
                      color: KidTokens.sky700,
                      background: KidTokens.surfaceSky,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatBar(String label, IconData icon, int value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: KidTokens.space1),
          SizedBox(
            width: 78,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: KidTokens.inkMuted),
            ),
          ),
          Expanded(
            child: QuestProgressBar(
              value: value / 100,
              color: color,
              height: 8,
            ),
          ),
          const SizedBox(width: KidTokens.space1),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.right,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: KidTokens.midnight),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _doAction(PetV2 pet, String action, String message) async {
    try {
      PetV2 updated;
      switch (action) {
        case 'feed':
          updated = await _service.feedPet(pet.id);
        case 'play':
          updated = await _service.playWithPet(pet.id);
        case 'sleep':
          updated = await _service.sleepPet(pet.id);
        case 'clean':
          updated = await _service.cleanPet(pet.id);
        default:
          return;
      }
      if (!mounted) return;
      setState(() {
        final index = _pets.indexWhere((item) => item.id == pet.id);
        if (index != -1) _pets[index] = updated;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${pet.name} $message!')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not care for ${pet.name}: $error')),
        );
      }
    }
  }
}

class _PetAction extends StatelessWidget {
  const _PetAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KidTokens.card.withValues(alpha: 0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KidTokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: KidTokens.space2,
            horizontal: 2,
          ),
          decoration: BoxDecoration(
            color: KidTokens.background,
            borderRadius: BorderRadius.circular(KidTokens.radiusMd),
            border: Border.all(color: KidTokens.border),
          ),
          child: Column(
            children: [
              Icon(icon, color: KidTokens.sky700, size: 20),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: KidTokens.midnight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

