import 'package:flutter/material.dart';
import 'package:kiddo_child/core/ui/quest_atlas_ui.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/data/repositories/avatar_repository.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class AvatarSelectionScreen extends StatefulWidget {
  final VoidCallback? onComplete;

  const AvatarSelectionScreen({super.key, this.onComplete});

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {
  String _selectedId = '';
  bool _saving = false;

  List<BaseAvatarConfig> get _avatars => BaseAvatars.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your avatar')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              KidTokens.space4,
              KidTokens.space4,
              KidTokens.space4,
              0,
            ),
            child: QuestPageHeader(
              eyebrow: 'Avatar studio',
              title: 'Pick a look',
              subtitle: 'You can change it again whenever you like.',
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(KidTokens.space4),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 120,
                mainAxisSpacing: KidTokens.space3,
                crossAxisSpacing: KidTokens.space3,
                childAspectRatio: 0.9,
              ),
              itemCount: _avatars.length,
              itemBuilder: (context, index) =>
                  _buildAvatarTile(_avatars[index]),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildAvatarTile(BaseAvatarConfig config) {
    final isSelected = _selectedId == config.id;

    return GestureDetector(
      onTap: () => setState(() => _selectedId = config.id),
      child: AnimatedContainer(
        duration: KidTokens.durationFast,
        decoration: BoxDecoration(
          color: isSelected ? KidTokens.surfaceSky : KidTokens.card,
          borderRadius: BorderRadius.circular(KidTokens.radiusLg),
          border: Border.all(
            color: isSelected ? KidTokens.sky : KidTokens.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: config.skinColor,
                shape: BoxShape.circle,
                border: Border.all(color: KidTokens.border, width: 2),
              ),
              child: Center(
                child: Icon(
                  config.gender == AvatarGender.female
                      ? Icons.face_3_rounded
                      : Icons.face_2_rounded,
                  color: config.hairColor,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: KidTokens.space1),
            Text(
              config.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isSelected ? KidTokens.sky700 : KidTokens.inkMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            Icon(
              config.gender == AvatarGender.female
                  ? Icons.female_rounded
                  : Icons.male_rounded,
              size: 12,
              color: isSelected ? KidTokens.sky700 : KidTokens.inkMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(
        KidTokens.space4,
        KidTokens.space3,
        KidTokens.space4,
        MediaQuery.paddingOf(context).bottom + KidTokens.space3,
      ),
      decoration: const BoxDecoration(
        color: KidTokens.card,
        border: Border(top: BorderSide(color: KidTokens.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          onPressed: _selectedId.isNotEmpty && !_saving ? _handleChoose : null,
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Choose this avatar'),
        ),
      ),
    );
  }

  Future<void> _handleChoose() async {
    setState(() => _saving = true);
    try {
      // Save only the base avatar and keep the child's current equipment.
      final current = await AvatarRepository.fetchAvatar();
      await AvatarRepository.saveAvatar(
        baseAvatar: _selectedId,
        equippedItems: current.equippedItems,
      );
      if (!mounted) return;
      widget.onComplete?.call();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save: $error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
