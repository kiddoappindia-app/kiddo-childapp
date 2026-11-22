import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

void main() {
  test('legacy categories map to canonical slots', () {
    expect(AvatarItemCategory.top.canonical, AvatarItemCategory.shirt);
    expect(AvatarItemCategory.bottom.canonical, AvatarItemCategory.pants);
    expect(AvatarItemCategory.back.canonical, AvatarItemCategory.backpack);
    expect(AvatarItemCategory.necklace.canonical, AvatarItemCategory.accessory);
    expect(AvatarItemCategory.watch.canonical, AvatarItemCategory.accessory);
    expect(AvatarItemCategory.hand.canonical, AvatarItemCategory.accessory);
    expect(AvatarItemCategory.effect.canonical, AvatarItemCategory.animation);
    expect(AvatarItemCategory.hair.canonical, AvatarItemCategory.hair);
  });

  test('every catalog item appears under exactly one canonical tab', () {
    const tabs = [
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
    final seen = <String>[];
    for (final tab in tabs) {
      final items = AvatarCatalogNew.byCategory(tab);
      expect(items, isNotEmpty, reason: '${tab.name} tab is empty');
      seen.addAll(items.map((i) => i.assetId));
    }
    expect(seen.length, AvatarCatalogNew.items.length);
    expect(seen.toSet().length, seen.length);
  });

  test('shirt, pants, backpack, accessory and animation have content', () {
    expect(AvatarCatalogNew.byCategory(AvatarItemCategory.shirt), hasLength(8));
    expect(AvatarCatalogNew.byCategory(AvatarItemCategory.pants), hasLength(6));
    expect(
      AvatarCatalogNew.byCategory(AvatarItemCategory.backpack),
      hasLength(5),
    );
    expect(
      AvatarCatalogNew.byCategory(AvatarItemCategory.accessory),
      hasLength(9),
    );
    expect(
      AvatarCatalogNew.byCategory(AvatarItemCategory.animation),
      hasLength(4),
    );
  });

  test('unknown asset ids return null instead of another item', () {
    expect(AvatarCatalogNew.byAssetId('does_not_exist'), isNull);
    expect(AvatarCatalogNew.byAssetId('hair_long')?.name, 'Long Flowing');
  });

  test('gender-visible counts match the filtered shelf', () {
    const tabs = [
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
    for (final gender in AvatarGender.values) {
      for (final tab in tabs) {
        final expected = AvatarCatalogNew.byCategory(
          tab,
        ).where((i) => i.gender == null || i.gender == gender).length;
        expect(AvatarCatalogNew.countFor(tab, gender), expected);
        expect(AvatarCatalogNew.visibleFor(tab, gender), hasLength(expected));
      }
    }
    expect(
      AvatarCatalogNew.countFor(AvatarItemCategory.hair, AvatarGender.female),
      lessThan(AvatarCatalogNew.byCategory(AvatarItemCategory.hair).length),
      reason: 'the rail must not advertise male-only hair to a female buddy',
    );
  });
}
