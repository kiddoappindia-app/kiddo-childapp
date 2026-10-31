import 'package:flutter/material.dart';
import 'package:kiddo_shared/models/avatar_models.dart';

/// Legacy avatar data model for backward compat during migration.
/// New code should use [AvatarState], [EquippedItems], [AvatarItem] instead.
class AvatarData {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isUnlocked;

  const AvatarData({
    required this.id,
    required this.name,
    required this.icon,
    this.color = Colors.blueGrey,
    this.isUnlocked = true,
  });
}

/// Legacy avatar options - kept for backward compat
class AvatarOptions {
  static const List<AvatarData> avatars = [
    AvatarData(id: 'rocket-kid', name: 'Rocket Kid', icon: Icons.rocket_launch_rounded, color: Color(0xFF4FC3F7)),
    AvatarData(id: 'space-ranger', name: 'Space Ranger', icon: Icons.stars_rounded, color: Color(0xFF7C4DFF)),
    AvatarData(id: 'princess', name: 'Princess', icon: Icons.auto_awesome_rounded, color: Color(0xFFEC407A)),
    AvatarData(id: 'superhero', name: 'Superhero', icon: Icons.flash_on_rounded, color: Color(0xFFEF5350)),
    AvatarData(id: 'ninja', name: 'Ninja', icon: Icons.nightlight_round, color: Color(0xFF37474F)),
    AvatarData(id: 'pirate', name: 'Pirate', icon: Icons.diamond_rounded, color: Color(0xFF8D6E63)),
    AvatarData(id: 'dinosaur', name: 'T-Rex', icon: Icons.energy_savings_leaf_rounded, color: Color(0xFF66BB6A)),
    AvatarData(id: 'robot', name: 'Robot', icon: Icons.smart_toy_rounded, color: Color(0xFF90A4AE)),
    AvatarData(id: 'dragon', name: 'Dragon', icon: Icons.local_fire_department_rounded, color: Color(0xFFFF7043)),
    AvatarData(id: 'unicorn', name: 'Unicorn', icon: Icons.water_drop_rounded, color: Color(0xFFCE93D8)),
    AvatarData(id: 'knight', name: 'Knight', icon: Icons.shield_rounded, color: Color(0xFF78909C)),
    AvatarData(id: 'wizard', name: 'Wizard', icon: Icons.explore_rounded, color: Color(0xFF5C6BC0)),
    AvatarData(id: 'real-boy', name: 'Real Boy', icon: Icons.face_4_rounded, color: Color(0xFF81D4FA)),
    AvatarData(id: 'real-girl', name: 'Real Girl', icon: Icons.face_6_rounded, color: Color(0xFFF48FB1)),
  ];

  static AvatarData getById(String id) {
    return avatars.firstWhere(
      (a) => a.id == id,
      orElse: () => avatars.first,
    );
  }
}

/// AnimatedAvatar - kept for backward compat.
/// Uses the engine's EquippedItems for rendering.
class AnimatedAvatar extends StatefulWidget {
  final String avatarId;
  final double size;
  final bool showBounce;
  final Map<String, String?> equippedItems;

  const AnimatedAvatar({
    super.key,
    required this.avatarId,
    this.size = 100,
    this.showBounce = false,
    this.equippedItems = const {},
  });

  @override
  State<AnimatedAvatar> createState() => _AnimatedAvatarState();
}

class _AnimatedAvatarState extends State<AnimatedAvatar>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    if (widget.showBounce) {
      _bounceController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AnimatedAvatar old) {
    super.didUpdateWidget(old);
    if (widget.showBounce && !old.showBounce) {
      _bounceController.repeat(reverse: true);
    } else if (!widget.showBounce && old.showBounce) {
      _bounceController.stop();
      _bounceController.reset();
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatarData = AvatarOptions.getById(widget.avatarId);

    return AnimatedBuilder(
      animation: Listenable.merge([_bounceController, _burstController]),
      builder: (context, child) {
        final offset = _bounceController.value * 8.0;
        final burstScale = _burstController.value > 0
            ? 1.0 + (0.2 * (1.0 - _burstController.value))
            : 1.0;

        return Transform.translate(
          offset: Offset(0, -offset),
          child: Transform.scale(
            scale: burstScale,
            child: child,
          ),
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: avatarData.color.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(
            color: avatarData.color.withValues(alpha: 0.4),
            width: 2,
          ),
        ),
        child: Icon(
          avatarData.icon,
          size: widget.size * 0.55,
          color: avatarData.color,
        ),
      ),
    );
  }
}

// ============================================================
// MIGRATION HELPERS
// ============================================================

/// Maps old avatar data to the new EquippedItems structure.
/// Reads the old flat key-value pairs and converts to the new modular format.
EquippedItems migrateOldEquippedToNew(Map<String, String> oldEquipped) {
  return EquippedItems(
    hair: oldEquipped['hair'] ?? '',
    eyes: oldEquipped['eyes'] ?? '',
    eyebrows: oldEquipped['eyebrows'] ?? '',
    mouth: oldEquipped['mouth'] ?? '',
    skinTone: oldEquipped['skin'] ?? '',
    shirt: oldEquipped['top'] ?? '',
    pants: oldEquipped['bottom'] ?? '',
    shoes: oldEquipped['shoes'] ?? '',
    hat: oldEquipped['hat'] ?? '',
    glasses: oldEquipped['glasses'] ?? '',
    backpack: oldEquipped['back'] ?? '',
    accessory: oldEquipped['necklace'] ?? oldEquipped['watch'] ?? oldEquipped['hand'] ?? '',
    pet: oldEquipped['pet'] ?? '',
    animation: oldEquipped['effect'] ?? '',
    frame: oldEquipped['frame'] ?? '',
    background: oldEquipped['background'] ?? '',
    nose: oldEquipped['nose'] ?? '',
  );
}

/// Creates an old-style map from new EquippedItems (for backward compat API calls)
Map<String, String> equipNewToOldMap(EquippedItems items) {
  return {
    'hair': items.hair,
    'eyes': items.eyes,
    'eyebrows': items.eyebrows,
    'mouth': items.mouth,
    'skin': items.skinTone,
    'top': items.shirt,
    'bottom': items.pants,
    'shoes': items.shoes,
    'hat': items.hat,
    'glasses': items.glasses,
    'back': items.backpack,
    'necklace': items.accessory,
    'pet': items.pet,
    'effect': items.animation,
  };
}

/// Migrate a complete old avatar JSON to the new format for the API
Map<String, dynamic> migrateOldAvatarJson(Map<String, dynamic> oldJson) {
  final oldEquipped = Map<String, String>.from(
    (oldJson['equippedItems'] as Map<String, dynamic>?)?.map(
      (k, v) => MapEntry(k, v?.toString() ?? ''),
    ) ?? {},
  );
  return {
    'baseAvatar': oldJson['baseAvatar'] ?? 'zara',
    'gender': oldJson['gender'] ?? 'female',
    'equippedItems': migrateOldEquippedToNew(oldEquipped).toJson(),
  };
}
