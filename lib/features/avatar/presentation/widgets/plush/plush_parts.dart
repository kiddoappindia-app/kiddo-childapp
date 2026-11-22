import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_palette.dart';

enum PlushHairStyle {
  bob,
  long,
  curly,
  twinTails,
  sidePony,
  braids,
  afro,
  spiky,
  pixie,
  messy,
  sidePart,
  slick,
  fauxHawk,
  bowl,
}

enum PlushEyeStyle { sparkle, squint, sleepy, star, round, cool }

enum PlushBrowStyle { arched, straight, angry, surprised, sad }

enum PlushMouthStyle {
  bigSmile,
  smallSmile,
  openLaugh,
  surprise,
  frown,
  tongue,
}

enum PlushTopStyle {
  tee,
  hoodie,
  denimJacket,
  school,
  jersey,
  superhero,
  winterCoat,
  festivalDress,
}

enum PlushBottomStyle { jeans, cargo, skirt, shorts, joggers, kurta }

enum PlushShoeStyle { sneakers, school, sandals, running, boots }

enum PlushHatStyle { cap, beanie, crown, flowerCrown, birthday, headphones }

enum PlushGlassesStyle { round, star, heart, cool }

enum PlushAccessoryStyle {
  goldChain,
  pearl,
  shell,
  medal,
  smartWatch,
  band,
  wand,
  sword,
  flag,
}

enum PlushBackStyle { wings, jetpack, backpack, bow, cape }

enum PlushPetStyle { panda, puppy, kitten, dragon, bunny, turtle, fox }

enum PlushEffectStyle { sparkle, fire, rainbow, halo }

extension PlushTopStyleX on PlushTopStyle {
  Color get fabric {
    switch (this) {
      case PlushTopStyle.tee:
        return const Color(0xFFF7F4EE);
      case PlushTopStyle.hoodie:
        return const Color(0xFF7B61FF);
      case PlushTopStyle.denimJacket:
        return const Color(0xFF6E8FB5);
      case PlushTopStyle.school:
        return const Color(0xFF2F4A6D);
      case PlushTopStyle.jersey:
        return const Color(0xFF4EA8DE);
      case PlushTopStyle.superhero:
        return const Color(0xFFEF6F6C);
      case PlushTopStyle.winterCoat:
        return const Color(0xFF2C4A4A);
      case PlushTopStyle.festivalDress:
        return const Color(0xFFE88FB0);
    }
  }

  Color get accent {
    switch (this) {
      case PlushTopStyle.school:
        return KidTokens.marigold;
      case PlushTopStyle.jersey:
        return KidTokens.white;
      case PlushTopStyle.superhero:
        return KidTokens.marigold;
      case PlushTopStyle.festivalDress:
        return KidTokens.marigold;
      default:
        return PlushPalette.edge(fabric);
    }
  }
}

extension PlushBottomStyleX on PlushBottomStyle {
  Color get fabric {
    switch (this) {
      case PlushBottomStyle.jeans:
        return const Color(0xFF4A7C8E);
      case PlushBottomStyle.cargo:
        return const Color(0xFF8B8B83);
      case PlushBottomStyle.skirt:
        return const Color(0xFF6B8E9E);
      case PlushBottomStyle.shorts:
        return const Color(0xFF7CB342);
      case PlushBottomStyle.joggers:
        return const Color(0xFF3A3A3A);
      case PlushBottomStyle.kurta:
        return const Color(0xFFF7EEDB);
    }
  }
}

extension PlushShoeStyleX on PlushShoeStyle {
  Color get fabric {
    switch (this) {
      case PlushShoeStyle.sneakers:
        return const Color(0xFFF7F4EE);
      case PlushShoeStyle.school:
        return const Color(0xFF2C3E50);
      case PlushShoeStyle.sandals:
        return const Color(0xFFF2B8B5);
      case PlushShoeStyle.running:
        return const Color(0xFF4EA8DE);
      case PlushShoeStyle.boots:
        return const Color(0xFF8B5A2B);
    }
  }
}

extension PlushHatStyleX on PlushHatStyle {
  Color get fabric {
    switch (this) {
      case PlushHatStyle.cap:
        return const Color(0xFF4E7FB0);
      case PlushHatStyle.beanie:
        return const Color(0xFF7B61FF);
      case PlushHatStyle.crown:
        return KidTokens.marigold;
      case PlushHatStyle.flowerCrown:
        return const Color(0xFFF2B8B5);
      case PlushHatStyle.birthday:
        return KidTokens.coral;
      case PlushHatStyle.headphones:
        return KidTokens.midnight;
    }
  }

  Color get accent {
    switch (this) {
      case PlushHatStyle.flowerCrown:
        return const Color(0xFFA8C3A0);
      case PlushHatStyle.crown:
        return KidTokens.coral;
      default:
        return KidTokens.white;
    }
  }
}

extension PlushAccessoryStyleX on PlushAccessoryStyle {
  Color get metal {
    switch (this) {
      case PlushAccessoryStyle.goldChain:
      case PlushAccessoryStyle.medal:
      case PlushAccessoryStyle.wand:
        return KidTokens.marigold;
      case PlushAccessoryStyle.pearl:
        return const Color(0xFFF5F2E8);
      case PlushAccessoryStyle.shell:
        return const Color(0xFFF3C6A5);
      case PlushAccessoryStyle.smartWatch:
        return KidTokens.midnight;
      case PlushAccessoryStyle.band:
        return KidTokens.sky;
      case PlushAccessoryStyle.sword:
        return const Color(0xFFB9C4D0);
      case PlushAccessoryStyle.flag:
        return const Color(0xFF7B61FF);
    }
  }
}

extension PlushPetStyleX on PlushPetStyle {
  Color get body {
    switch (this) {
      case PlushPetStyle.panda:
        return const Color(0xFFF7F4EE);
      case PlushPetStyle.puppy:
        return const Color(0xFFD4A373);
      case PlushPetStyle.kitten:
        return const Color(0xFFF2B8B5);
      case PlushPetStyle.dragon:
        return const Color(0xFFA8C3A0);
      case PlushPetStyle.bunny:
        return const Color(0xFFF2ECE2);
      case PlushPetStyle.turtle:
        return const Color(0xFFA8C3A0);
      case PlushPetStyle.fox:
        return const Color(0xFFE58B4A);
    }
  }

  Color get accent {
    switch (this) {
      case PlushPetStyle.panda:
        return KidTokens.midnight;
      case PlushPetStyle.puppy:
        return const Color(0xFF8B5A2B);
      case PlushPetStyle.kitten:
        return const Color(0xFFF7F4EE);
      case PlushPetStyle.dragon:
        return const Color(0xFF4F7D5C);
      case PlushPetStyle.bunny:
        return const Color(0xFFF2B8B5);
      case PlushPetStyle.turtle:
        return const Color(0xFF6B8E5A);
      case PlushPetStyle.fox:
        return const Color(0xFFF7F4EE);
    }
  }
}

extension PlushEffectStyleX on PlushEffectStyle {
  Color get color {
    switch (this) {
      case PlushEffectStyle.sparkle:
        return KidTokens.marigold;
      case PlushEffectStyle.fire:
        return KidTokens.coral;
      case PlushEffectStyle.rainbow:
        return KidTokens.sky;
      case PlushEffectStyle.halo:
        return KidTokens.marigold;
    }
  }
}

/// Asset-id to style resolution for every catalog item.
class PlushParts {
  const PlushParts._();

  static const Map<String, PlushHairStyle> hair = {
    'hair_short_bob': PlushHairStyle.bob,
    'hair_long': PlushHairStyle.long,
    'hair_curly': PlushHairStyle.curly,
    'hair_twintail': PlushHairStyle.twinTails,
    'hair_side_pony': PlushHairStyle.sidePony,
    'hair_braids': PlushHairStyle.braids,
    'hair_afro': PlushHairStyle.afro,
    'hair_spiky': PlushHairStyle.spiky,
    'hair_pixie': PlushHairStyle.pixie,
    'hair_messy': PlushHairStyle.messy,
    'hair_side_part': PlushHairStyle.sidePart,
    'hair_slick': PlushHairStyle.slick,
    'hair_faux_hawk': PlushHairStyle.fauxHawk,
    'hair_bowl': PlushHairStyle.bowl,
  };

  static const Map<String, PlushEyeStyle> eyes = {
    'eyes_big_sparkle': PlushEyeStyle.sparkle,
    'eyes_happy_squint': PlushEyeStyle.squint,
    'eyes_sleepy': PlushEyeStyle.sleepy,
    'eyes_star': PlushEyeStyle.star,
    'eyes_round': PlushEyeStyle.round,
    'eyes_cool': PlushEyeStyle.cool,
  };

  static const Map<String, PlushBrowStyle> brows = {
    'brows_arched': PlushBrowStyle.arched,
    'brows_straight': PlushBrowStyle.straight,
    'brows_angry': PlushBrowStyle.angry,
    'brows_surprised': PlushBrowStyle.surprised,
    'brows_sad': PlushBrowStyle.sad,
  };

  static const Map<String, PlushMouthStyle> mouths = {
    'mouth_big_smile': PlushMouthStyle.bigSmile,
    'mouth_small_smile': PlushMouthStyle.smallSmile,
    'mouth_open_laugh': PlushMouthStyle.openLaugh,
    'mouth_surprise': PlushMouthStyle.surprise,
    'mouth_frown': PlushMouthStyle.frown,
    'mouth_tongue': PlushMouthStyle.tongue,
  };

  static const Map<String, Color> skins = {
    'skin_fair': Color(0xFFF5D6C6),
    'skin_tan': Color(0xFFE8C5A0),
    'skin_olive': Color(0xFFD4A574),
    'skin_brown': Color(0xFFA0714F),
    'skin_dark': Color(0xFF6B4226),
  };

  static const Map<String, PlushTopStyle> tops = {
    'top_white_tee': PlushTopStyle.tee,
    'top_purple_hoodie': PlushTopStyle.hoodie,
    'top_denim_jacket': PlushTopStyle.denimJacket,
    'top_school': PlushTopStyle.school,
    'top_jersey': PlushTopStyle.jersey,
    'top_superhero': PlushTopStyle.superhero,
    'top_winter_coat': PlushTopStyle.winterCoat,
    'top_festival_dress': PlushTopStyle.festivalDress,
  };

  static const Map<String, PlushBottomStyle> bottoms = {
    'bottom_jeans': PlushBottomStyle.jeans,
    'bottom_cargo': PlushBottomStyle.cargo,
    'bottom_skirt': PlushBottomStyle.skirt,
    'bottom_shorts': PlushBottomStyle.shorts,
    'bottom_joggers': PlushBottomStyle.joggers,
    'bottom_kurta': PlushBottomStyle.kurta,
  };

  static const Map<String, PlushShoeStyle> shoes = {
    'shoes_sneakers': PlushShoeStyle.sneakers,
    'shoes_school': PlushShoeStyle.school,
    'shoes_sandals': PlushShoeStyle.sandals,
    'shoes_running': PlushShoeStyle.running,
    'shoes_boots': PlushShoeStyle.boots,
  };

  static const Map<String, PlushHatStyle> hats = {
    'hat_cap': PlushHatStyle.cap,
    'hat_beanie': PlushHatStyle.beanie,
    'hat_crown': PlushHatStyle.crown,
    'hat_flower_crown': PlushHatStyle.flowerCrown,
    'hat_birthday': PlushHatStyle.birthday,
    'hat_headphones': PlushHatStyle.headphones,
  };

  static const Map<String, PlushGlassesStyle> glasses = {
    'glasses_round': PlushGlassesStyle.round,
    'glasses_star': PlushGlassesStyle.star,
    'glasses_heart': PlushGlassesStyle.heart,
    'glasses_cool': PlushGlassesStyle.cool,
  };

  static const Map<String, PlushAccessoryStyle> accessories = {
    'necklace_gold': PlushAccessoryStyle.goldChain,
    'necklace_pearl': PlushAccessoryStyle.pearl,
    'necklace_shell': PlushAccessoryStyle.shell,
    'necklace_medal': PlushAccessoryStyle.medal,
    'watch_smart': PlushAccessoryStyle.smartWatch,
    'watch_band': PlushAccessoryStyle.band,
    'hand_wand': PlushAccessoryStyle.wand,
    'hand_sword': PlushAccessoryStyle.sword,
    'hand_flag': PlushAccessoryStyle.flag,
  };

  static const Map<String, PlushBackStyle> backs = {
    'back_wings': PlushBackStyle.wings,
    'back_jetpack': PlushBackStyle.jetpack,
    'back_backpack': PlushBackStyle.backpack,
    'back_bow': PlushBackStyle.bow,
    'back_cape': PlushBackStyle.cape,
  };

  static const Map<String, PlushPetStyle> pets = {
    'pet_panda': PlushPetStyle.panda,
    'pet_puppy': PlushPetStyle.puppy,
    'pet_kitten': PlushPetStyle.kitten,
    'pet_dragon': PlushPetStyle.dragon,
    'pet_bunny': PlushPetStyle.bunny,
    'pet_turtle': PlushPetStyle.turtle,
    'pet_fox': PlushPetStyle.fox,
  };

  static const Map<String, PlushEffectStyle> effects = {
    'effect_sparkle': PlushEffectStyle.sparkle,
    'effect_fire': PlushEffectStyle.fire,
    'effect_rainbow': PlushEffectStyle.rainbow,
    'effect_star_halo': PlushEffectStyle.halo,
  };

  /// Pose items are behaviour previews and never change the saved look.
  static const Set<String> poses = {
    'pose_hero',
    'pose_dance',
    'pose_victory',
    'pose_peace',
  };

  static final Set<String> knownAssetIds = {
    ...hair.keys,
    ...eyes.keys,
    ...brows.keys,
    ...mouths.keys,
    ...skins.keys,
    ...tops.keys,
    ...bottoms.keys,
    ...shoes.keys,
    ...hats.keys,
    ...glasses.keys,
    ...accessories.keys,
    ...backs.keys,
    ...pets.keys,
    ...effects.keys,
    ...poses,
  };

  static PlushHairStyle? hairFrom(String id) => hair[id];
  static PlushEyeStyle? eyesFrom(String id) => eyes[id];
  static PlushBrowStyle? browsFrom(String id) => brows[id];
  static PlushMouthStyle? mouthFrom(String id) => mouths[id];
  static Color? skinFrom(String id) => skins[id];
  static PlushTopStyle? topFrom(String id) => tops[id];
  static PlushBottomStyle? bottomFrom(String id) => bottoms[id];
  static PlushShoeStyle? shoeFrom(String id) => shoes[id];
  static PlushHatStyle? hatFrom(String id) => hats[id];
  static PlushGlassesStyle? glassesFrom(String id) => glasses[id];
  static PlushAccessoryStyle? accessoryFrom(String id) => accessories[id];
  static PlushBackStyle? backFrom(String id) => backs[id];
  static PlushPetStyle? petFrom(String id) => pets[id];
  static PlushEffectStyle? effectFrom(String id) => effects[id];
}
