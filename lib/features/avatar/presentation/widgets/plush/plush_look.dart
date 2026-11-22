import 'package:flutter/material.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_parts.dart';

/// Immutable description of everything the plush painter needs to draw.
///
/// Resolution is pure: the same base avatar and equipped items always produce
/// the same look, and unknown asset ids fall back to the base default rather
/// than to another item's art.
class PlushLook {
  const PlushLook({
    required this.hair,
    required this.eyes,
    required this.brows,
    required this.mouth,
    required this.skin,
    required this.top,
    required this.bottom,
    required this.shoes,
    required this.hairColor,
    required this.eyeColor,
    this.hat,
    this.glasses,
    this.accessory,
    this.back,
    this.pet,
    this.effect,
  });

  final PlushHairStyle hair;
  final PlushEyeStyle eyes;
  final PlushBrowStyle brows;
  final PlushMouthStyle mouth;
  final PlushTopStyle top;
  final PlushBottomStyle bottom;
  final PlushShoeStyle shoes;
  final PlushHatStyle? hat;
  final PlushGlassesStyle? glasses;
  final PlushAccessoryStyle? accessory;
  final PlushBackStyle? back;
  final PlushPetStyle? pet;
  final PlushEffectStyle? effect;
  final Color skin;
  final Color hairColor;
  final Color eyeColor;

  static final Set<String> _warned = {};

  static void _warnUnknown(String field, String id) {
    if (_warned.add(id)) {
      debugPrint('[Plush] Unknown $field asset "$id"; using the base default.');
    }
  }

  static PlushLook resolve(BaseAvatarConfig base, EquippedItems equipped) {
    for (final (field, id, known) in <(String, String, bool)>[
      ('hair', equipped.hair, PlushParts.hairFrom(equipped.hair) != null),
      ('eyes', equipped.eyes, PlushParts.eyesFrom(equipped.eyes) != null),
      (
        'eyebrows',
        equipped.eyebrows,
        PlushParts.browsFrom(equipped.eyebrows) != null,
      ),
      ('mouth', equipped.mouth, PlushParts.mouthFrom(equipped.mouth) != null),
      (
        'skin',
        equipped.skinTone,
        PlushParts.skinFrom(equipped.skinTone) != null,
      ),
      ('shirt', equipped.shirt, PlushParts.topFrom(equipped.shirt) != null),
      ('pants', equipped.pants, PlushParts.bottomFrom(equipped.pants) != null),
      ('shoes', equipped.shoes, PlushParts.shoeFrom(equipped.shoes) != null),
      ('hat', equipped.hat, PlushParts.hatFrom(equipped.hat) != null),
      (
        'glasses',
        equipped.glasses,
        PlushParts.glassesFrom(equipped.glasses) != null,
      ),
      (
        'accessory',
        equipped.accessory,
        PlushParts.accessoryFrom(equipped.accessory) != null,
      ),
      (
        'backpack',
        equipped.backpack,
        PlushParts.backFrom(equipped.backpack) != null,
      ),
      ('pet', equipped.pet, PlushParts.petFrom(equipped.pet) != null),
      (
        'animation',
        equipped.animation,
        PlushParts.effectFrom(equipped.animation) != null,
      ),
    ]) {
      if (id.isNotEmpty && !known) _warnUnknown(field, id);
    }

    return PlushLook(
      hair:
          PlushParts.hairFrom(equipped.hair) ??
          PlushParts.hairFrom(base.defaultHair) ??
          PlushHairStyle.long,
      eyes:
          PlushParts.eyesFrom(equipped.eyes) ??
          PlushParts.eyesFrom(base.defaultEyes) ??
          PlushEyeStyle.sparkle,
      brows:
          PlushParts.browsFrom(equipped.eyebrows) ??
          PlushParts.browsFrom(base.defaultEyebrows) ??
          PlushBrowStyle.arched,
      mouth:
          PlushParts.mouthFrom(equipped.mouth) ??
          PlushParts.mouthFrom(base.defaultMouth) ??
          PlushMouthStyle.bigSmile,
      top:
          PlushParts.topFrom(equipped.shirt) ??
          PlushParts.topFrom(base.defaultTop) ??
          PlushTopStyle.tee,
      bottom:
          PlushParts.bottomFrom(equipped.pants) ??
          PlushParts.bottomFrom(base.defaultBottom) ??
          PlushBottomStyle.jeans,
      shoes:
          PlushParts.shoeFrom(equipped.shoes) ??
          PlushParts.shoeFrom(base.defaultShoes) ??
          PlushShoeStyle.sneakers,
      hat: PlushParts.hatFrom(equipped.hat),
      glasses: PlushParts.glassesFrom(equipped.glasses),
      accessory: PlushParts.accessoryFrom(equipped.accessory),
      back: PlushParts.backFrom(equipped.backpack),
      pet: PlushParts.petFrom(equipped.pet),
      effect: PlushParts.effectFrom(equipped.animation),
      skin: PlushParts.skinFrom(equipped.skinTone) ?? base.skinColor,
      hairColor: base.hairColor,
      eyeColor: base.eyeColor,
    );
  }

  PlushLook copyWithHair(PlushHairStyle value) => _with(hair: value);
  PlushLook copyWithEyes(PlushEyeStyle value) => _with(eyes: value);
  PlushLook copyWithBrows(PlushBrowStyle value) => _with(brows: value);
  PlushLook copyWithMouth(PlushMouthStyle value) => _with(mouth: value);
  PlushLook copyWithTop(PlushTopStyle value) => _with(top: value);
  PlushLook copyWithBottom(PlushBottomStyle value) => _with(bottom: value);
  PlushLook copyWithShoes(PlushShoeStyle value) => _with(shoes: value);
  PlushLook copyWithHat(PlushHatStyle value) => _with(hat: value);
  PlushLook copyWithGlasses(PlushGlassesStyle value) => _with(glasses: value);
  PlushLook copyWithAccessory(PlushAccessoryStyle value) =>
      _with(accessory: value);
  PlushLook copyWithBack(PlushBackStyle value) => _with(back: value);
  PlushLook copyWithPet(PlushPetStyle value) => _with(pet: value);
  PlushLook copyWithEffect(PlushEffectStyle value) => _with(effect: value);

  PlushLook _with({
    PlushHairStyle? hair,
    PlushEyeStyle? eyes,
    PlushBrowStyle? brows,
    PlushMouthStyle? mouth,
    PlushTopStyle? top,
    PlushBottomStyle? bottom,
    PlushShoeStyle? shoes,
    PlushHatStyle? hat,
    PlushGlassesStyle? glasses,
    PlushAccessoryStyle? accessory,
    PlushBackStyle? back,
    PlushPetStyle? pet,
    PlushEffectStyle? effect,
  }) {
    return PlushLook(
      hair: hair ?? this.hair,
      eyes: eyes ?? this.eyes,
      brows: brows ?? this.brows,
      mouth: mouth ?? this.mouth,
      top: top ?? this.top,
      bottom: bottom ?? this.bottom,
      shoes: shoes ?? this.shoes,
      hat: hat ?? this.hat,
      glasses: glasses ?? this.glasses,
      accessory: accessory ?? this.accessory,
      back: back ?? this.back,
      pet: pet ?? this.pet,
      effect: effect ?? this.effect,
      skin: skin,
      hairColor: hairColor,
      eyeColor: eyeColor,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PlushLook &&
        other.hair == hair &&
        other.eyes == eyes &&
        other.brows == brows &&
        other.mouth == mouth &&
        other.top == top &&
        other.bottom == bottom &&
        other.shoes == shoes &&
        other.hat == hat &&
        other.glasses == glasses &&
        other.accessory == accessory &&
        other.back == back &&
        other.pet == pet &&
        other.effect == effect &&
        other.skin == skin &&
        other.hairColor == hairColor &&
        other.eyeColor == eyeColor;
  }

  @override
  int get hashCode => Object.hash(
    hair,
    eyes,
    brows,
    mouth,
    top,
    bottom,
    shoes,
    hat,
    glasses,
    accessory,
    back,
    pet,
    effect,
    skin,
    hairColor,
    eyeColor,
  );
}
