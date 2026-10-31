# KidDo Child App

The child experience of KidDo - learn, play, and earn rewards. Built with Flutter, sharing all models/services/themes via the `kiddo_shared` package.

## Features

- Child dashboard (dashboard / legacy / redesign variants)
- Games hub: chess, math blitz, memory match, brain break, focus timer, knowledge quest, online games, pattern tap
- Gamification: achievements, badges, challenges, missions, quest map, streaks, XP
- Avatar studio, pet care, virtual home, world map, daily journey
- Reward store, tasks journey, leaderboard, events, notifications, school tab

## Run

```bash
flutter pub get
flutter run                  # default device
flutter run -d chrome        # web (dev)
flutter run -d windows       # windows (dev)
```

## Web

```bash
flutter build web            # production build -> build/web
flutter run -d chrome
```

Serve the production build with any static server, e.g. `python -m http.server 8080 -d build/web` or `npx serve build/web`.

> Note: use a local web server (not `file://`) so Firebase, .env loading and CORS work.

## Dependencies

- `kiddo_shared` (local, `../../packages/kiddo_shared`) - models, services, theme engine
- Firebase (core/auth/messaging), provider, http, lottie, flutter_animate, google_fonts, flutter_tts, shared_preferences, flutter_secure_storage, image_picker, webview_flutter, flutter_local_notifications, simple_chess_board, chess

## Platforms

Android, iOS, Web, Windows.
