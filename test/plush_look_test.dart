import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_parts.dart';

void main() {
  test('base defaults fill an empty equipped look', () {
    final look = PlushLook.resolve(BaseAvatars.byId('lily'), EquippedItems());
    expect(look.hair, PlushHairStyle.twinTails);
    expect(look.top, PlushTopStyle.tee);
    expect(look.bottom, PlushBottomStyle.skirt);
    expect(look.skin, const Color(0xFFFFE0BD));
    expect(look.hairColor, const Color(0xFFD4A373));
  });

  test('equipped items override base defaults and keep base hair color', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('leo'),
      EquippedItems(
        hair: 'hair_afro',
        shirt: 'top_superhero',
        pants: 'bottom_cargo',
      ),
    );
    expect(look.hair, PlushHairStyle.afro);
    expect(look.top, PlushTopStyle.superhero);
    expect(look.bottom, PlushBottomStyle.cargo);
    expect(look.hairColor, BaseAvatars.byId('leo').hairColor);
  });

  test('legacy keys resolve through EquippedItems', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('zara'),
      EquippedItems.fromOldMap({
        'top': 'top_purple_hoodie',
        'back': 'back_cape',
      }),
    );
    expect(look.top, PlushTopStyle.hoodie);
    expect(look.back, PlushBackStyle.cape);
  });

  test('every catalog asset id is a known plush part', () {
    final missing = AvatarCatalogNew.items
        .map((i) => i.assetId)
        .where((id) => !PlushParts.knownAssetIds.contains(id))
        .toList();
    expect(missing, isEmpty);
  });

  test('unknown ids fall back to the base default', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('zara'),
      EquippedItems(hair: 'hair_from_the_future'),
    );
    expect(look.hair, PlushHairStyle.long);
  });

  test('skin items override the base skin color', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('zara'),
      EquippedItems(skinTone: 'skin_dark'),
    );
    expect(look.skin, const Color(0xFF6B4226));
  });
}
