# Plush Companion Avatar + Studio Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the container/icon avatar with a hand-sewn plush character that is riggable for a future companion AI, and rebuild Avatar Studio as a light, real-preview workshop.

**Architecture:** A pure `PlushLook` resolves base avatar + equipped items into style enums. A single `CustomPainter` draws those enums on a fixed 240×280 canvas, driven by behaviour values (`expression`, `pose`, `gaze`, `mouthOpen`, `blink`, `breath`). `PlushAvatarView` owns only the idle ticker; `ModularAvatar` becomes a thin provider adapter. The studio keeps `AvatarProvider` for data but renders through the new widgets.

**Tech Stack:** Flutter, Dart, `CustomPainter`, `provider`, existing `KidTokens` and `kiddo_shared` models. No new packages, no raster assets.

**Spec:** `kiddo-child-app/docs/superpowers/specs/2026-11-22-plush-companion-avatar-design.md`

## Global Constraints

- Child release version: `1.2.0+14`.
- No new dependencies, no network images, no generated raster art.
- All drawing in code on the 240×280 design canvas; scale once via `Canvas.scale`.
- Studio uses `ThemeMode.light` surfaces: `KidTokens.background`, `card`, `surfaceMarigold`, `surfaceSky`.
- Palette: `midnight`, `sky`, `marigold`, `coral`, plus `oat #F4E7D3`, `linen #EADCC8`, `sage #A8C3A0`, `rose #F2B8B5`, `denim #6E8FB5`.
- Unknown asset IDs render a neutral fallback and `debugPrint` once; never another item's art.
- All motion respects `MediaQuery.disableAnimations`.
- Existing 53 child tests must keep passing.
- Keep `ModularAvatar(size:, animate:)` API for the one existing call site.

## Review Focus

- Backend sends a legacy or unknown `assetId` → neutral fallback, no exception, no wrong item.
- A tile at 32 px must still read as the item it represents (no text in the painting).
- 320 dp width with 1.3× text scale → no overflow in stage, rail, shelf, or save bar.
- App backgrounded or reduced motion on → ticker stops or renders a static pose; no runaway frames.
- A look saved by an older build (legacy keys) renders identically after the rewrite.

---

### Task 1: Canonical categories and catalog fixes

**Files:**
- Modify: `lib/features/avatar/domain/entities/avatar_models.dart` (add `canonical` to `AvatarItemCategoryX`)
- Modify: `lib/features/avatar/data/datasources/avatar_catalog_new.dart` (`byCategory`, `byAssetId`)
- Test: `test/avatar_catalog_test.dart` (create)

**Interfaces:**
- Produces: `AvatarItemCategory get canonical` on `AvatarItemCategoryX`; `static List<AvatarItem> byCategory(AvatarItemCategory)`; `static AvatarItem? byAssetId(String)`.

- [ ] **Step 1: Write the failing test**

```dart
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
      AvatarItemCategory.hair, AvatarItemCategory.eyes,
      AvatarItemCategory.eyebrows, AvatarItemCategory.mouth,
      AvatarItemCategory.skin, AvatarItemCategory.shirt,
      AvatarItemCategory.pants, AvatarItemCategory.shoes,
      AvatarItemCategory.hat, AvatarItemCategory.glasses,
      AvatarItemCategory.accessory, AvatarItemCategory.backpack,
      AvatarItemCategory.pet, AvatarItemCategory.animation,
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
    expect(AvatarCatalogNew.byCategory(AvatarItemCategory.backpack), hasLength(5));
    expect(AvatarCatalogNew.byCategory(AvatarItemCategory.accessory), hasLength(9));
    expect(AvatarCatalogNew.byCategory(AvatarItemCategory.animation), hasLength(4));
  });

  test('unknown asset ids return null instead of another item', () {
    expect(AvatarCatalogNew.byAssetId('does_not_exist'), isNull);
    expect(AvatarCatalogNew.byAssetId('hair_long')?.name, 'Long Flowing');
  });
}
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/avatar_catalog_test.dart`
Expected: FAIL — `canonical` is not defined.

- [ ] **Step 3: Implement canonical mapping**

In `avatar_models.dart`, add to `AvatarItemCategoryX`:

```dart
AvatarItemCategory get canonical {
  switch (this) {
    case AvatarItemCategory.top:
      return AvatarItemCategory.shirt;
    case AvatarItemCategory.bottom:
      return AvatarItemCategory.pants;
    case AvatarItemCategory.back:
      return AvatarItemCategory.backpack;
    case AvatarItemCategory.necklace:
    case AvatarItemCategory.watch:
    case AvatarItemCategory.hand:
      return AvatarItemCategory.accessory;
    case AvatarItemCategory.effect:
      return AvatarItemCategory.animation;
    default:
      return this;
  }
}
```

- [ ] **Step 4: Implement catalog normalization**

```dart
static List<AvatarItem> byCategory(AvatarItemCategory category) {
  final target = category.canonical;
  return items.where((i) => i.category.canonical == target).toList();
}

static AvatarItem? byAssetId(String assetId) {
  if (assetId.isEmpty) return null;
  for (final item in items) {
    if (item.assetId == assetId) return item;
  }
  return null;
}
```

- [ ] **Step 5: Run tests**

Run: `flutter test --no-pub test/avatar_catalog_test.dart`
Expected: PASS (all four).

- [ ] **Step 6: Commit**

```bash
git add lib/features/avatar/domain/entities/avatar_models.dart lib/features/avatar/data/datasources/avatar_catalog_new.dart test/avatar_catalog_test.dart
git commit -m "fix(avatar): normalize catalog categories and reject unknown asset ids"
```

---

### Task 2: Plush palette, look, and part grammar

**Files:**
- Create: `lib/features/avatar/presentation/widgets/plush/plush_palette.dart`
- Create: `lib/features/avatar/presentation/widgets/plush/plush_look.dart`
- Create: `lib/features/avatar/presentation/widgets/plush/plush_parts.dart`
- Test: `test/plush_look_test.dart` (create)

**Interfaces:**
- Produces: `class PlushPalette` (`oat`, `linen`, `sage`, `rose`, `denim`, `shade`, `tint`, `edge`); `class PlushLook` with `resolve(BaseAvatarConfig, EquippedItems)`, fields `hair`, `eyes`, `brows`, `mouth`, `skin`, `top`, `bottom`, `shoes`, `hat`, `glasses`, `accessory`, `back`, `pet`, `effect`, `hairColor`, `eyeColor`, plus convenience copies `copyWithHair`, `copyWithTop`, `copyWithBottom`, `copyWithShoes`, `copyWithHat`, `copyWithGlasses`, `copyWithAccessory`, `copyWithBack`, `copyWithPet`, `copyWithEffect`; enums `PlushHairStyle` (14), `PlushEyeStyle` (6), `PlushBrowStyle` (5), `PlushMouthStyle` (6), `PlushTopStyle` (8), `PlushBottomStyle` (6), `PlushShoeStyle` (5), `PlushHatStyle` (6), `PlushGlassesStyle` (4), `PlushAccessoryStyle` (9), `PlushBackStyle` (5), `PlushPetStyle` (7), `PlushEffectStyle` (4); `class PlushParts` with `static Set<String> get knownAssetIds`.

- [ ] **Step 1: Write the failing test**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/data/datasources/avatar_catalog_new.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_parts.dart';

void main() {
  test('base defaults fill an empty equipped look', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('lily'),
      EquippedItems(),
    );
    expect(look.hair, PlushHairStyle.twinTails);
    expect(look.top, PlushTopStyle.tee);
    expect(look.bottom, PlushBottomStyle.skirt);
    expect(look.skin, const Color(0xFFFFE0BD));
    expect(look.hairColor, const Color(0xFFD4A373));
  });

  test('equipped items override base defaults and keep base hair color', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('leo'),
      EquippedItems(hair: 'hair_afro', shirt: 'top_superhero', pants: 'bottom_cargo'),
    );
    expect(look.hair, PlushHairStyle.afro);
    expect(look.top, PlushTopStyle.superhero);
    expect(look.bottom, PlushBottomStyle.cargo);
    expect(look.hairColor, BaseAvatars.byId('leo').hairColor);
  });

  test('legacy keys resolve through EquippedItems', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('zara'),
      EquippedItems.fromOldMap({'top': 'top_hoodie', 'back': 'back_cape'}),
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

  test('unknown ids fall back to a neutral default', () {
    final look = PlushLook.resolve(
      BaseAvatars.byId('zara'),
      EquippedItems(hair: 'hair_from_the_future'),
    );
    expect(look.hair, PlushHairStyle.long);
  });
}
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_look_test.dart`
Expected: FAIL — files do not exist.

- [ ] **Step 3: Implement palette**

```dart
class PlushPalette {
  const PlushPalette._();
  static const oat = Color(0xFFF4E7D3);
  static const linen = Color(0xFFEADCC8);
  static const sage = Color(0xFFA8C3A0);
  static const rose = Color(0xFFF2B8B5);
  static const denim = Color(0xFF6E8FB5);
  static Color shade(Color c) => Color.lerp(c, KidTokens.midnight, 0.12)!;
  static Color tint(Color c) => Color.lerp(c, KidTokens.white, 0.08)!;
  static Color edge(Color c) => Color.lerp(c, KidTokens.midnight, 0.22)!;
}
```

- [ ] **Step 4: Implement enums and mappings**

Write exhaustive `switch` mappings in `plush_parts.dart`, one function per category (`hairFrom`, `eyesFrom`, ...), returning defaults for unknown values. `knownAssetIds` is the union of every mapped id plus the base avatar defaults. Sleeve length, fabric colors and shoe styles live in the enums' extension getters (e.g. `PlushTopStyle.fabric`).

- [ ] **Step 5: Implement `PlushLook.resolve`**

Start from the base config defaults, overlay non-empty equipped fields, resolve `skin_*` to a color, and keep `base.hairColor` / `base.eyeColor`. Return a `const`-friendly value object with all 14 style fields.

- [ ] **Step 6: Run tests**

Run: `flutter test --no-pub test/plush_look_test.dart`
Expected: PASS (five tests).

- [ ] **Step 7: Commit**

```bash
git add lib/features/avatar/presentation/widgets/plush test/plush_look_test.dart
git commit -m "feat(avatar): add plush look resolution and 94-item part grammar"
```

---

### Task 3: Painter core — body, limbs, shoes, shadow

**Files:**
- Create: `lib/features/avatar/presentation/widgets/plush/plush_painter.dart`
- Create: `lib/features/avatar/presentation/widgets/plush/plush_avatar_view.dart`
- Create: `lib/features/avatar/presentation/widgets/plush/plush_focus.dart`
- Modify: `lib/features/avatar/presentation/widgets/avatar_body.dart`
- Test: `test/plush_painter_test.dart` (create)

**Interfaces:**
- Consumes: `PlushLook`, `PlushPalette`.
- Produces: `enum PlushExpression { smile, joy, surprise, sad, sleepy, thinking }`; `enum PlushPose { idle, wave, celebrate, listen, think, sleep }`; `enum PlushFocus { full, head, torso, feet, pet }`; `class PlushPainter extends CustomPainter` with constructor `PlushPainter({required look, expression = smile, pose = idle, gaze = Offset.zero, mouthOpen = 0, blink = 0, breath = 0, focus = full})`; `class PlushAvatarView extends StatefulWidget` with the same parameters plus `size`.

- [ ] **Step 1: Write the failing test**

```dart
EquippedItems equipOnly(AvatarItem item) {
  final base = EquippedItems();
  switch (item.category.canonical) {
    case AvatarItemCategory.hair:
      return base.copyWith({'hair': item.assetId});
    case AvatarItemCategory.eyes:
      return base.copyWith({'eyes': item.assetId});
    case AvatarItemCategory.eyebrows:
      return base.copyWith({'eyebrows': item.assetId});
    case AvatarItemCategory.mouth:
      return base.copyWith({'mouth': item.assetId});
    case AvatarItemCategory.skin:
      return base.copyWith({'skin': item.assetId});
    case AvatarItemCategory.shirt:
      return base.copyWith({'shirt': item.assetId});
    case AvatarItemCategory.pants:
      return base.copyWith({'pants': item.assetId});
    case AvatarItemCategory.shoes:
      return base.copyWith({'shoes': item.assetId});
    case AvatarItemCategory.hat:
      return base.copyWith({'hat': item.assetId});
    case AvatarItemCategory.glasses:
      return base.copyWith({'glasses': item.assetId});
    case AvatarItemCategory.accessory:
      return base.copyWith({'accessory': item.assetId});
    case AvatarItemCategory.backpack:
      return base.copyWith({'backpack': item.assetId});
    case AvatarItemCategory.pet:
      return base.copyWith({'pet': item.assetId});
    case AvatarItemCategory.animation:
      return base.copyWith({'animation': item.assetId});
    default:
      return base;
  }
}

testWidgets('plush avatar paints every catalog look at three sizes', (tester) async {
  for (final item in AvatarCatalogNew.items) {
    final look = PlushLook.resolve(BaseAvatars.byId('zara'), equipOnly(item));
    for (final size in [32.0, 96.0, 300.0]) {
      await tester.pumpWidget(MaterialApp(
        home: Center(child: PlushAvatarView(look: look, size: size)),
      ));
      expect(tester.takeException(), isNull);
    }
  }
}, timeout: const Timeout(Duration(minutes: 5)));
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_painter_test.dart`
Expected: FAIL — `PlushAvatarView` is not defined.

- [ ] **Step 3: Implement the painter skeleton and body**

Draw on the 240×280 canvas: contact shadow, legs, shoes, torso (pear path), arms, hands, neck, head base, ears. Build `Path`s in design units and cache them in `static final Map<String, Path>` keyed by style, so later tasks reuse them at any size. `shouldRepaint` compares all fields.

First create `plush_focus.dart` with `enum PlushFocus` and the five rects; `full` is `Rect.fromLTWH(0, 0, 240, 280)`. The painter applies the crop in `paint`.

- [ ] **Step 4: Implement seam and stitch helpers**

`void _stitch(Canvas c, Path path, Color color)` walks `path.computeMetrics()` and draws 4 px dashes with 4 px gaps at 0.6 stroke width. Seams run down the outside of arms, legs, and torso sides.

- [ ] **Step 5: Implement `PlushAvatarView`**

`StatefulWidget` with a 2.4 s breathing controller, a randomised blink timer (4–6 s), and `MediaQuery.disableAnimations` handling. Wraps the painter in `RepaintBoundary` and `SizedBox.square`.

- [ ] **Step 6: Replace `ModularAvatar` internals**

Keep `ModularAvatar({size, animate})`; read `AvatarProvider`, build `PlushLook.resolve(provider.baseConfig, provider.previewEquipped)`, forward `provider.currentAnimation` as a pose/expression, and render `PlushAvatarView`.

- [ ] **Step 7: Run tests**

Run: `flutter test --no-pub test/plush_painter_test.dart test/plush_look_test.dart`
Expected: PASS, no paint exceptions.

- [ ] **Step 8: Commit**

```bash
git add lib/features/avatar/presentation/widgets/plush lib/features/avatar/presentation/widgets/avatar_body.dart test/plush_painter_test.dart
git commit -m "feat(avatar): paint plush body, limbs and rig-driven view"
```

---

### Task 4: Face, expressions, and speech mouth

**Files:**
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_painter.dart`
- Test: `test/plush_face_test.dart` (create)

**Interfaces:**
- Consumes: `PlushExpression`, `mouthOpen`, `blink`, `gaze`.
- Produces: no new public API; expression overrides are internal.

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('every expression and mouth state paints', (tester) async {
  final look = PlushLook.resolve(BaseAvatars.byId('mia'), EquippedItems());
  for (final e in PlushExpression.values) {
    for (final open in [0.0, 0.5, 1.0]) {
      await tester.pumpWidget(MaterialApp(home: Center(
        child: PlushAvatarView(look: look, expression: e, mouthOpen: open, size: 220),
      )));
      expect(tester.takeException(), isNull);
    }
  }
});
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_face_test.dart`
Expected: FAIL — expression parameter missing or paint throws.

- [ ] **Step 3: Implement eyes, brows, noses, mouths**

Six eye styles (sparkle, squint, sleepy, star, round, cool), five brows, six mouths, satin-stitch highlight, cheeks. All strokes use `StrokeCap.round`.

- [ ] **Step 4: Implement expression overrides**

`joy` → happy arcs; `surprise` → wide eyes + O; `sad` → sad brows + small frown; `sleepy` → half lids; `thinking` → up-left gaze + flat mouth. `mouthOpen > 0` overlays the speaking mouth with width `lerp(6, 26, mouthOpen)`.

- [ ] **Step 5: Run tests**

Run: `flutter test --no-pub test/plush_face_test.dart`
Expected: PASS.

- [ ] **Step 6: Commit**

```bash
git add lib/features/avatar/presentation/widgets/plush/plush_painter.dart test/plush_face_test.dart
git commit -m "feat(avatar): embroidered plush face, expressions and speech mouth"
```

---

### Task 5: Hair — fourteen silhouettes

**Files:**
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_painter.dart`
- Test: `test/plush_hair_test.dart` (create)

**Interfaces:**
- Consumes: `PlushLook.hair`, `PlushLook.hairColor`.
- Produces: internal `_drawHairBack` / `_drawHairFront`.

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('all 14 hair styles paint distinctly', (tester) async {
  for (final style in PlushHairStyle.values) {
    final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: look.copyWithHair(style), size: 200))));
    expect(tester.takeException(), isNull);
  }
});
```

Add `PlushLook copyWithHair(PlushHairStyle)` to `plush_look.dart` for tests and the studio preview.

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_hair_test.dart`
Expected: FAIL — `copyWithHair` missing.

- [ ] **Step 3: Implement the hair grammar**

Back layer: long, twin tails, side pony, braids, afro, curly volume. Front layer: bangs/side sweep for bob, pixie, messy, side part, slick, faux hawk, bowl, spiky. Each style differs in at least two of: silhouette, part line, bangs shape, volume. Add a stitched hairline on long styles.

- [ ] **Step 4: Verify no style falls back**

Assert in the test that `look.hair` equals the requested style for all 14.

- [ ] **Step 5: Run tests and commit**

Run: `flutter test --no-pub test/plush_hair_test.dart`

```bash
git add lib/features/avatar/presentation/widgets/plush test/plush_hair_test.dart
git commit -m "feat(avatar): fourteen plush hair silhouettes"
```

---

### Task 6: Outfits — tops, bottoms, shoes

**Files:**
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_painter.dart`
- Test: `test/plush_outfit_test.dart` (create)

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('all tops, bottoms and shoes paint at tile size', (tester) async {
  final base = PlushLook.resolve(BaseAvatars.byId('leo'), EquippedItems());
  for (final top in PlushTopStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithTop(top), size: 56))));
    expect(tester.takeException(), isNull, reason: top.name);
  }
  for (final bottom in PlushBottomStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithBottom(bottom), size: 56))));
    expect(tester.takeException(), isNull, reason: bottom.name);
  }
  for (final shoe in PlushShoeStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithShoes(shoe), size: 56))));
    expect(tester.takeException(), isNull, reason: shoe.name);
  }
});
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_outfit_test.dart`
Expected: FAIL — `copyWithTop` missing.

- [ ] **Step 3: Implement tops**

Tee (short sleeves, hem stitch), hoodie (hood behind neck, kangaroo pocket), denim jacket (lapels, pockets, buttons), school blazer (collar, tie, badge), jersey (number patch, stripes), superhero (chest emblem, belt), winter coat (thick collar, buttons, longer hem), festival dress (flared skirt, trim).

- [ ] **Step 4: Implement bottoms and shoes**

Jeans, cargo (side pockets), skirt (pleats), shorts, joggers (cuffs), kurta (long hem, side slit). Sneakers, school shoes, sandals, running shoes, boots — distinct soles and laces.

- [ ] **Step 5: Add `copyWithTop/Bottom/Shoes`, run tests, commit**

```bash
git add lib/features/avatar/presentation/widgets/plush test/plush_outfit_test.dart
git commit -m "feat(avatar): plush tops, bottoms and shoes with distinct silhouettes"
```

---

### Task 7: Accessories, hats, glasses, back items, pets, effects

**Files:**
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_painter.dart`
- Test: `test/plush_accessories_test.dart` (create)

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('hats, glasses, accessories, back items, pets and effects paint', (tester) async {
  final base = PlushLook.resolve(BaseAvatars.byId('ava'), EquippedItems());
  for (final hat in PlushHatStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithHat(hat), size: 120))));
    expect(tester.takeException(), isNull, reason: hat.name);
  }
  for (final glasses in PlushGlassesStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithGlasses(glasses), size: 120))));
    expect(tester.takeException(), isNull, reason: glasses.name);
  }
  for (final accessory in PlushAccessoryStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithAccessory(accessory), size: 120))));
    expect(tester.takeException(), isNull, reason: accessory.name);
  }
  for (final back in PlushBackStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithBack(back), size: 120))));
    expect(tester.takeException(), isNull, reason: back.name);
  }
  for (final pet in PlushPetStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithPet(pet), size: 120))));
    expect(tester.takeException(), isNull, reason: pet.name);
  }
  for (final effect in PlushEffectStyle.values) {
    await tester.pumpWidget(MaterialApp(home: Center(
      child: PlushAvatarView(look: base.copyWithEffect(effect), size: 120))));
    expect(tester.takeException(), isNull, reason: effect.name);
  }
});
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_accessories_test.dart`
Expected: FAIL — copy helpers missing.

- [ ] **Step 3: Implement hats and glasses**

Cap (brim), beanie (fold), crown (points + beads), flower crown (petals), birthday hat (cone + pompom), headphones (band + cups). Round, star, heart, sunglasses — all with bridge and temple arms.

- [ ] **Step 4: Implement accessories and back items**

Four necklaces (chain links, pearls, shells, medal), two watches, wand, sword, flag. Wings, jetpack, backpack, bow, cape behind the torso.

- [ ] **Step 5: Implement pets and effects**

Seven pets with distinct ears/tails: panda, puppy, kitten, dragon (wings + tail), bunny, turtle (shell), fox. Effects: sparkle ring, fire fringe, rainbow arc, star halo.

- [ ] **Step 6: Run tests and commit**

```bash
git add lib/features/avatar/presentation/widgets/plush test/plush_accessories_test.dart
git commit -m "feat(avatar): plush hats, glasses, accessories, pets and effects"
```

---

### Task 8: Focus crops and item previews

**Files:**
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_focus.dart`
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_painter.dart`
- Test: `test/plush_focus_test.dart` (create)

**Interfaces:**
- Produces: `PlushFocus focusForCategory(AvatarItemCategory)`; `Widget buildItemPreview(AvatarItem item, {double size = 56})`; `PlushLook equippedFromItem(AvatarItem item)`.

- [ ] **Step 1: Write the failing test**

```dart
test('category focus mapping covers every tab', () {
  expect(focusForCategory(AvatarItemCategory.hair), PlushFocus.head);
  expect(focusForCategory(AvatarItemCategory.shirt), PlushFocus.torso);
  expect(focusForCategory(AvatarItemCategory.shoes), PlushFocus.feet);
  expect(focusForCategory(AvatarItemCategory.pet), PlushFocus.pet);
  expect(focusForCategory(AvatarItemCategory.animation), PlushFocus.full);
  for (final c in AvatarItemCategory.values) {
    expect(() => focusForCategory(c), returnsNormally);
  }
});
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/plush_focus_test.dart`
Expected: FAIL — `focusForCategory` undefined.

- [ ] **Step 3: Implement focus translation**

`PlushPainter.paint` translates/scales the canvas so the focus rect fills the box: head `(34, 24, 172, 130)`, torso `(30, 120, 180, 100)`, feet `(60, 200, 120, 70)`, pet `(150, 200, 80, 70)`, full `(0, 0, 240, 280)`. Hide the stage shadow for non-full focus.

- [ ] **Step 4: Implement preview builder**

`Widget buildItemPreview(AvatarItem item, {double size = 56})` resolves a look that equips only that item (base defaults elsewhere) and paints with `focusForCategory(item.category)`. Export from `plush_focus.dart`.

- [ ] **Step 5: Run tests and commit**

```bash
git add lib/features/avatar/presentation/widgets/plush test/plush_focus_test.dart
git commit -m "feat(avatar): focus crops and real item previews"
```

---

### Task 9: Studio rewrite

**Files:**
- Modify: `lib/features/avatar/presentation/pages/avatar_studio_screen.dart`
- Create: `lib/features/avatar/presentation/widgets/studio/studio_stage.dart`
- Create: `lib/features/avatar/presentation/widgets/studio/studio_rail.dart`
- Create: `lib/features/avatar/presentation/widgets/studio/studio_shelf.dart`
- Test: `test/avatar_studio_widgets_test.dart` (create)

**Interfaces:**
- Consumes: `PlushAvatarView`, `buildItemPreview`, `focusForCategory`, `AvatarProvider`.
- Produces: `StudioStage({look, name, onTapAvatar, onChangeBase})`; `StudioRail({categories, selected, onSelect})`; `StudioShelf({items, equippedIds, ownedIds, level, onSelect})`. These take plain values so tests need no providers.

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('stage, rail and shelf render at 320dp with 1.3x text', (tester) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
  await tester.pumpWidget(MaterialApp(
    home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
      child: Scaffold(body: Column(children: [
        StudioStage(look: look, name: 'Zara', onTapAvatar: () {}, onChangeBase: () {}),
        StudioRail(categories: const [AvatarItemCategory.hair], selected: AvatarItemCategory.hair, onSelect: (_) {}),
        Expanded(child: StudioShelf(items: AvatarCatalogNew.byCategory(AvatarItemCategory.hair), equippedIds: const {}, ownedIds: const {}, level: 9, onSelect: (_) {})),
      ])),
    ),
  ));
  expect(tester.takeException(), isNull);
  expect(find.text('Zara'), findsOneWidget);
});
```

- [ ] **Step 2: Run and confirm failure**

Run: `flutter test --no-pub test/avatar_studio_widgets_test.dart`
Expected: FAIL — widgets undefined.

- [ ] **Step 3: Implement the light chrome**

Replace the midnight app bar with a white/transparent bar, dark back arrow, title "Avatar Studio", subtitle "Your plush companion", search and filter icon buttons. Remove the wallet and settings action. Body background `KidTokens.background`.

- [ ] **Step 4: Implement the stage**

White card, marigold arch, sky floor disc, `PlushAvatarView` at 42% of shortest side, name plate, "Change buddy" pill that opens a horizontal base-avatar sheet with head-focus previews. Tap the plush plays a wave.

- [ ] **Step 5: Implement the rail and shelf**

Rail: canonical tabs with counts, active midnight pill. Shelf: 3 columns on phones / 4 on wide, white cards, 56 px `buildItemPreview`, name, owned/price/level badge, marigold selected ring. Locked items show a lock and required level, computed from the real `level`.

- [ ] **Step 6: Implement the save bar**

White bar, midnight "Save look" button, reset text action when dirty, unsaved dot on the title, bottom safe-area padding.

- [ ] **Step 7: Wire the studio**

Keep `_loadFuture`, search, filters, sort and `_saveAvatar`. Category list derives from `AvatarItemCategory` canonical tabs with items. Pose selection calls `playAnimation`, never `equipItem`.

- [ ] **Step 8: Run tests and commit**

Run: `flutter test --no-pub test/avatar_studio_widgets_test.dart`

```bash
git add lib/features/avatar/presentation/pages/avatar_studio_screen.dart lib/features/avatar/presentation/widgets/studio test/avatar_studio_widgets_test.dart
git commit -m "feat(avatar): light studio with stage, canonical rail and real previews"
```

---

### Task 10: Motion, accessibility, and contact sheet

**Files:**
- Modify: `lib/features/avatar/presentation/widgets/plush/plush_avatar_view.dart`
- Create: `test/avatar_contact_sheet_test.dart`

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('reduced motion renders a static plush', (tester) async {
  final look = PlushLook.resolve(BaseAvatars.byId('zara'), EquippedItems());
  await tester.pumpWidget(MaterialApp(home: MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: Center(child: PlushAvatarView(look: look, size: 200)))));
  await tester.pump(const Duration(seconds: 5));
  expect(tester.takeException(), isNull);
});
```

- [ ] **Step 2: Implement reduced motion and lifecycle**

When `disableAnimations` is true, stop the ticker and render pose values at rest. Pause the ticker in `didChangeAppLifecycleState` when not resumed.

- [ ] **Step 3: Write the contact-sheet harness**

In `avatar_contact_sheet_test.dart`, paint a 6×4 grid per group (hair, outfits, pets, effects) into a `RepaintBoundary`, export PNGs to `C:\Users\saran\AppData\Local\Temp\opencode\plush_sheets`, and assert all 94 asset ids appear.

- [ ] **Step 4: Run the sheet and inspect**

Run: `flutter test --no-pub test/avatar_contact_sheet_test.dart`
Expected: PASS and PNGs written. Inspect the sheets for silhouette collisions; fix any two items that read the same.

- [ ] **Step 5: Commit**

```bash
git add lib/features/avatar/presentation/widgets/plush/plush_avatar_view.dart test/avatar_contact_sheet_test.dart
git commit -m "test(avatar): contact sheets and reduced-motion coverage"
```

---

### Task 11: Agent guidance, release, verification

**Files:**
- Create: `kiddo-child-app/AGENTS.md`
- Modify: `../kiddo-webapp/AGENTS.md` (append KidDo project section)
- Modify: `pubspec.yaml` (`1.2.0+14`)
- Modify: `../kiddo-webapp/public/app-releases.json`, `../kiddo-webapp/src/lib/app-releases.json` (via sync)

- [ ] **Step 1: Write `kiddo-child-app/AGENTS.md`**

Cover: repo layout, run/test/build commands, avatar architecture and the plush contract (never edit `PlushLook` enum names without updating `PlushParts`), the design doc and plan paths, release process, and the rule that unknown asset ids must fall back rather than substitute.

- [ ] **Step 2: Append the KidDo section to `kiddo-webapp/AGENTS.md`**

Below the Next.js block, add: monorepo layout, app release workflow (`npm run apps:sync`), version floors, and the avatar design doc pointer. Leave the generated block untouched.

- [ ] **Step 3: Bump the child version**

`version: 1.2.0+14` in `kiddo-child-app/pubspec.yaml`.

- [ ] **Step 4: Full verification**

Run:
```
flutter analyze
flutter test --no-pub
flutter build apk --release
```
Expected: analyzer clean, all tests pass, APK built.

- [ ] **Step 5: Sync and deploy**

```
cd kiddo-webapp
npm run apps:sync
git -c credential.helper= -c credential.helper=store push ...
```
Then verify the live manifest reports child `1.2.0` build `14` and the APK byte size matches.

- [ ] **Step 6: Commit**

```bash
git add AGENTS.md pubspec.yaml
git commit -m "docs: agent guidance; chore: child v1.2.0+14 plush avatar"
```
