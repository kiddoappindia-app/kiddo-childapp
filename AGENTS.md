# KidDo Child App — Agent Guide

Flutter child experience for KidDo. Read this before changing code; the plush
avatar design and plan live under `docs/superpowers/`.

## Commands

- `flutter pub get`
- `flutter analyze`
- `flutter test --no-pub`
- `flutter build apk --release`

## Layout

- `lib/app/` — bootstrap, routes, providers
- `lib/features/<feature>/` — data / domain / presentation
- `packages/kiddo_shared/` — models, services, theme (shared copy)
- `test/` — widget and unit tests; every feature change ships with one

## Plush companion avatar

The avatar is the body of the child's future companion AI. Treat it as a rig,
not a picture.

- `lib/features/avatar/presentation/widgets/plush/`
  - `plush_look.dart` — pure base + equipped resolution
  - `plush_parts.dart` — enum grammar and asset-id maps for all 94 items
  - `plush_painter.dart` — `CustomPainter` on a fixed 240×280 design canvas
  - `plush_avatar_view.dart` — idle ticker and behaviour parameters
  - `plush_preview.dart` — shelf thumbnails
  - `plush_focus.dart` — head / torso / feet / pet crops
- `lib/features/avatar/presentation/widgets/studio/` — stage, rail, shelf

Rules:

- Never rename a `Plush*Style` enum value without updating `PlushParts` and
  `PlushLook.resolve`.
- Unknown asset ids fall back to the base defaults; never substitute another
  item's art.
- Add a new item to `AvatarCatalogNew` and `PlushParts` in the same change.
- Keep the painter free of `Provider` access; `ModularAvatar` is the only
  adapter.
- Companion behaviour maps onto `expression`, `pose`, `gaze`, `mouthOpen`,
  `blink`, `breath`. Do not add a second rendering path.
- All motion must respect `MediaQuery.disableAnimations`.
- Catalog categories normalise through `AvatarItemCategory.canonical`; legacy
  keys (`top`, `bottom`, `back`, `necklace`, `watch`, `hand`, `effect`) must keep
  resolving.

## Release

1. Bump `version:` in `pubspec.yaml` (currently `1.3.1+18`).
2. Run `flutter analyze`, `flutter test --no-pub`, `flutter build apk --release`.
3. In `../kiddo-webapp`, run `npm run apps:sync`.
4. Commit both repos, then push to `main` with:
   `git -c credential.helper= -c credential.helper=store push origin main`
5. Verify `https://kiddoapp.in/app-releases.json` reports the new version and
   byte size, and that the APK URL serves it.

## Design docs

- `docs/superpowers/specs/2026-11-22-plush-companion-avatar-design.md`
- `docs/superpowers/plans/2026-11-22-plush-companion-avatar.md`
