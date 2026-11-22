# Plush Companion Avatar + Studio — Design

- Date: 2026-11-22
- App: `kiddo-child-app`
- Status: approved 2026-11-22 — implemented in child v1.2.0+14

## Intent

Children currently get an avatar assembled from plain `Container`s and Material
icons. Replace it with a soft-plush character that reads as a hand-sewn
companion, and rebuild the studio as a bright toy workshop that matches the
app's light theme.

The avatar is also the future body of each child's companion AI. The renderer is
therefore designed as a rig: a stable part tree plus a small behaviour surface
(expression, pose, gaze, mouth openness, blink) that an AI layer can drive later
without redrawing or re-authoring any item.

## Why now

- The current avatar looks like placeholder geometry, which undermines the
  product's craft.
- The studio hides 32 of its 94 catalog items and shows 8 empty tabs.
- Product has chosen the plush direction specifically because it becomes the
  AI toy companion later.

## Goals

1. One cohesive plush character, deterministic from base avatar + equipped items.
2. All 94 catalog items visible and visibly distinct.
3. Studio matches `ThemeMode.light` and works one-handed at 320 dp.
4. A riggable, AI-driveable renderer: behaviour is state, not a separate screen.
5. No raster or generated art; every shape is drawn in code.

## Non-goals

- No LLM, voice, or speech integration in this release.
- No backend, economy, or catalog-content changes.
- No parent-app avatar rendering changes.
- No new catalog items.

## Current-state findings

- `ModularAvatar` is capsules and icons: every hairstyle is the same rounded
  rectangle, pets are a circle with `Icons.pets`, shoes are one bar.
- `_getHairColor()` always returns Zara's hair colour, so every base avatar has
  navy hair.
- Catalog categories are legacy (`top`, `bottom`, `back`, `necklace`, `watch`,
  `hand`, `effect`) while the studio tabs ask for the new names (`shirt`,
  `pants`, `backpack`, `accessory`, `animation`). `byCategory` compares with
  `==`, so those items never appear.
- The studio hardcodes `midnight900` while the app runs `ThemeMode.light`.
- The app bar shows a fake `---` balance and a settings icon with an empty
  callback.
- `AvatarCatalogNew.byAssetId` falls back to `items.first` for unknown IDs,
  silently rendering the wrong item.
- Item cards compute `locked` as `... ? 1 : 1`, so the level gate is always
  `unlockLevel > 1`; level 1 items can look locked and higher-level logic never
  applies.

## Implementation shape

```
lib/features/avatar/presentation/widgets/plush/
  plush_avatar_view.dart   // public widget, behaviour parameters
  plush_look.dart          // base + equipped resolution, no Provider
  plush_painter.dart       // CustomPainter, caches paths
  plush_parts.dart         // assetId -> shape builders (the 94-item grammar)
  plush_palette.dart       // fabric tones and shade helpers
  plush_focus.dart         // head / torso / feet / pet crops for tiles
```

`avatar_body.dart` keeps `ModularAvatar` as a thin adapter that reads
`AvatarProvider` and forwards a `PlushLook`. The old container/icon renderer is
removed in the same change.

No data migration is needed: `EquippedItems.fromJson` and `copyWith` already map
legacy keys (`top`, `bottom`, `back`, `necklace`, `watch`, `hand`, `effect`) onto
the canonical fields.

## Follow-ups (not this release)

- Dashboard header swatch renders the plush head instead of an emoji/initial,
  using a locally cached saved look.
- Parent app shows the child's plush in approval and success surfaces.
- Companion controller that maps AI mood and speech onto the renderer contract.

## Art direction — hand-sewn plush

The direction is fabric, not a 3D render:

- **Materials**: matte felt, linen, and cotton. No gloss, no rim light, no
  gradient lighting, no specular highlights.
- **Construction**: 2.3 heads tall; rounded trapezoid head, pear-shaped torso,
  stitched seams down limbs, running-stitch dashes along hems and seams.
- **Faces**: embroidered. Brows and mouths are thread strokes; eyes are
  satin-stitch shapes with one small stitch highlight, never a glassy dot.
- **Shading**: one flat shade tone per fabric (toward midnight, 12%) and one
  flat highlight (toward white, 8%), applied as shapes — never gradients.
- **Edges**: a 1 px deeper-tone edge plus a soft contact shadow under the
  character, suggesting stuffed fabric thickness.
- **Palette**: existing `KidTokens` (midnight, sky, marigold, coral) plus fabric
  neutrals `oat #F4E7D3`, `linen #EADCC8`, `sage #A8C3A0`, `rose #F2B8B5`,
  `denim #6E8FB5`.
- **Pets**: same fabric grammar; each pet gets a distinct ear/tail silhouette.

## Character rig (future-ready)

Stable part tree, painted back to front:

```
root
├─ stageShadow
├─ aura            (effect_*)
├─ pet
├─ back            (back_*)
├─ legL / legR
├─ shoes
├─ torso
├─ armL / armR
├─ handL / handR
├─ neck
└─ head
   ├─ hairBack
   ├─ headBase
   ├─ ears
   ├─ hairFront
   ├─ cheeks
   ├─ brows
   ├─ eyesL / eyesR
   ├─ nose
   ├─ mouth
   ├─ glasses
   └─ hat
```

Renderer surface:

```dart
class PlushAvatarView extends StatelessWidget {
  const PlushAvatarView({
    required this.look,                    // base avatar + EquippedItems
    this.expression = PlushExpression.smile,
    this.pose = PlushPose.idle,
    this.gaze = Offset.zero,
    this.mouthOpen = 0,                    // 0..1, reserved for speech
    this.blink = 0,                        // 0..1
    this.breath = 0,                       // 0..1
    this.size = 200,
  });
}
```

- `PlushLook` resolves asset IDs to shapes; it never mutates `EquippedItems`.
- `PlushExpression` (smile, joy, surprise, sad, sleepy, thinking) overrides
  brows, eyes, and mouth without changing the equipped items.
- `PlushPose` (idle, wave, celebrate, listen, think, sleep) drives arm, head,
  and torso transforms.
- `mouthOpen` overlays a speaking mouth (three widths) on top of the resting
  mouth, so a future speech layer can animate talking without new art.
- Idle breathing and blinking are drivers of the same parameters, so the AI
  layer can take over the rig without a second rendering path.

### Look resolution

`PlushLook.resolve(base, equipped)` is pure:

- Start from `BaseAvatarConfig` defaults for hair, eyes, brows, mouth, tops,
  bottoms, and shoes.
- Overlay any non-empty `EquippedItems` field.
- Skin uses `skin_*` when present, otherwise `base.skinColor`.
- Hair uses `base.hairColor`; eye colour uses `base.eyeColor`.
- Drawing happens on a fixed 240 × 280 design canvas and is scaled to the
  requested size, so proportions never drift between the stage and a tile.

### AI integration contract

The companion layer needs no rendering changes:

| Companion state | Renderer input |
|---|---|
| listening | `pose: listen`, `gaze` follows the speaker, slow blink |
| thinking | `expression: thinking`, `pose: think` |
| speaking | `mouthOpen` driven by audio amplitude, `expression` from sentiment |
| celebrating | `pose: celebrate`, `expression: joy` |
| tired / bedtime | `expression: sleepy`, `pose: sleep`, low blink rate |
| sad / comfort | `expression: sad`, `pose: idle`, downward gaze |

A future controller owns these values; the avatar remains a pure function of
`look + behaviour state`.

### Widget boundary

`PlushAvatarView` takes a `PlushLook` and behaviour values only — no
`Provider` access — so it is testable and reusable outside the studio. A thin
`ModularAvatar` adapter keeps the current call site working; the studio is the
only consumer today.

## Item coverage (94)

| Category | Count | Silhouette approach |
|---|---|---|
| Hair | 14 | bob, long, curly, twin tails, side pony, braids, afro, spiky, pixie, messy, side part, slick, faux hawk, bowl |
| Eyes | 6 | sparkle, squint, sleepy, star, round, cool |
| Brows | 5 | arched, straight, angry, surprised, sad |
| Mouth | 6 | big smile, small smile, open laugh, O, frown, tongue |
| Skin | 5 | fair, tan, olive, brown, dark |
| Tops | 8 | tee, hoodie, denim jacket, school blazer, jersey, superhero, winter coat, festival dress |
| Bottoms | 6 | jeans, cargo, skirt, shorts, joggers, kurta |
| Shoes | 5 | sneakers, school, sandals, running, boots |
| Hats | 6 | cap, beanie, crown, flower crown, birthday, headphones |
| Glasses | 4 | round, star, heart, sunglasses |
| Accessories | 9 | 4 necklaces, 2 watches, wand, sword, flag |
| Back | 5 | wings, jetpack, backpack, bow, cape |
| Pets | 7 | panda, puppy, kitten, dragon, bunny, turtle, fox |
| Effects | 4 | sparkle, fire, rainbow, star halo |
| Poses | 4 | hero, dance, victory, peace |

Every asset ID maps to a distinct silhouette key. Unknown IDs render a neutral
fallback and log in debug — never another item's art.

## Studio redesign

- **Surface**: `KidTokens.background`, light throughout.
- **App bar**: back, "Avatar Studio", subtitle "Your plush companion", search
  and filter actions. Fake wallet and dead settings icon removed.
- **Stage card**: white card with a `surfaceMarigold` arch and `surfaceSky`
  floor disc, character at ~44% of screen height, name plate, "Change buddy"
  chip for the base avatar.
- **Category rail**: canonical categories only, with item counts; active pill is
  midnight with white text.
- **Shelf**: 3 columns on phones, 4 on wide; white cards; 56 px true previews
  rendered by the same painter; selected ring in marigold; owned / price /
  locked states readable at a glance. Locked state uses the child's real level
  and names the level required.
- **Save bar**: white with a top border, midnight "Save look" button, reset as
  text, unsaved dot on the title.
- **Accessibility**: 48 dp targets, text scaling respected, no colour-only
  selection state.
- **Empty state**: only for a search or filter with no matches.
- **Poses**: the Pose tab is a behaviour preview, not a saved look. Tapping a
  pose plays it for ~2 seconds, then returns to idle; it is never persisted.
- **Accessory slot**: necklace, watch, and hand items share one `accessory`
  slot (existing data model). The tab labels it "Accessory" and shows the
  current item; selecting another replaces it.
- **Preview crops** for shelf tiles: head for hair, eyes, brows, mouth, skin,
  hats, and glasses; torso and legs for tops, bottoms, and shoes; pet alone for
  pets; full figure for effects and poses.

## Category normalisation

Add `AvatarItemCategory.canonical`: `top → shirt`, `bottom → pants`,
`back → backpack`, `necklace|watch|hand → accessory`, `effect → animation`,
`pose → pose`.

`AvatarCatalogNew.byCategory` normalises both the item and the requested
category. Studio tabs are derived from canonical categories that actually have
items: hair, eyes, eyebrows, mouth, skin, shirt, pants, shoes, hat, glasses,
accessory, backpack, pet, animation, pose. Nose, frame, and background have no
catalog items and are hidden rather than shown empty. `byAssetId` returns `null`
for unknown IDs.

## Motion

- Breathing: 2.4 s sine, torso and head rise by 0.6% of height.
- Blink: every 4–6 s, 120 ms close/open, randomised.
- Wave / celebrate / listen: 1.2–1.8 s pose transitions with a small settle.
- Item equip: 220 ms squash-and-settle on the torso, no layout shift.
- All motion is disabled when `MediaQuery.disableAnimations` is true.

## Performance

- Cache `Path` objects per style in design units, then scale once on the canvas;
  no per-size path rebuilds.
- `shouldRepaint` compares look + behaviour state only.
- `RepaintBoundary` around the stage and every tile preview.
- Tile previews paint a cropped focus region (head, body, or pet), not the whole
  character.
- Idle animation runs through one `AnimationController`; no per-part tickers.
- `MediaQuery.disableAnimations` renders a static pose.

## Testing

- Unit: every catalog `assetId` resolves to a non-fallback part (94/94).
- Unit: canonical categories place every item in exactly one tab; no empty tabs.
- Unit: `byAssetId` returns `null` for unknown IDs.
- Widget: studio at 320×640 and 430×932 with no overflow; select, reset, save.
- Widget: `PlushAvatarView` paints at 32 / 96 / 300 px for every item without
  exceptions.
- Visual: a contact-sheet test paints heads, outfits, pets, and effects into a
  `RepaintBoundary`, exports PNGs under the session temp folder, and asserts the
  full 94-item set is present.
- Existing 53 child tests continue to pass.

## Rollout

- Child version `1.2.0+14`.
- Parent splash hardening (`1.1.1+15`) and the Settings edit-button removal ship
  in the same window.
- Build, sync, commit, push, deploy, verify the manifest.

## Risks

- 94 bespoke shapes is the bulk of the work; the silhouette grammar and contact
  sheets keep it consistent.
- Plush shading can drift into glossy 3D; the rule is flat shade shapes only,
  no gradients, no specular.
- Future speech may need visemes; this release ships three mouth shapes and the
  `mouthOpen` parameter, which is enough for talking motion and extendable.

## Calls made

- Keep the name "Avatar Studio".
- Midnight for the primary save action; marigold only for selection.
- Poses are behaviour presets, not catalog items that change the saved look.
