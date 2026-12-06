# Auto Rickshaw Rush — Flutter + Flame (2D side-view)

**Decision (6 Dec 2026, Pratik said "decide yourself"):** Flutter + Flame
for BOTH games, not React TSX. One stack for both, native mobile
performance, Flutter is Pratik's core skill, Codemagic builds APK/AAB
directly from the repo. React TSX would be web-only and need a
wrapper for an APK, and game-loop performance in the React DOM is
worse.

**Important:** this Flutter version is a **2D side-view** runner.
Flutter + Flame is 2D-only — a proper 3D runner stays in the Godot
project in the parent folder. The rules are the same as Godot
(3 lanes, jump, slide, near-miss combo, Garage meta, 3 routes);
only the camera changed: side view instead of behind-the-rickshaw.

## What it is

- 3 lanes (top / middle / bottom rows), swipe left/right or buttons
  to change lane, swipe up / tap to jump potholes, swipe down to
  slide under banners, dodge cars/buses/barricades, collect fares,
  shield/magnet power-ups, near-miss combo chained up to ×8, speed
  ramps 12 → 32 m/s (Godot `game_state.gd` constants).
- Garage meta: banked fares buy Shield Chassis (survive one crash),
  Fare Magnet, Turbo Meter. Routes: Marine Drive (free), Old Delhi
  (500 fares), Chennai Beach Road (1200), Jaipur Pink City (2500).
- Rickshaws: Yellow-Black Classic, Green-Cream Deluxe (800),
  Festival Special (2000). Drivers: Raju, Meera, Salim.

## Layout

```
flutter/
├── pubspec.yaml            # flame ^1.17, shared_preferences
├── lib/
│   ├── main.dart           # portrait-only, home route
│   ├── models/
│   │   ├── route.dart      # 4 routes — data/routes.json port
│   │   └── rickshaw.dart   # rickshaws, drivers, Garage — data port
│   ├── game/
│   │   ├── runner_state.dart   # speed/distance/fares/combo — Godot port
│   │   ├── spawner.dart        # waves, never blocks all 3 lanes — Godot port
│   │   ├── run_controller.dart # run + Garage + best (one notifier)
│   │   └── runner_game.dart    # FlameGame: pooled road, canvas render
│   ├── screens/
│   │   ├── home_screen.dart    # play / routes / Garage / rickshaws
│   │   └── game_screen.dart    # HUD + Flame road + swipe + buttons
│   └── utils/
│       └── responsive.dart # breakpoints, game-area sizing, 48px targets
└── test/
    └── runner_test.dart    # state + spawner tests (flutter test)
```

## Responsive — how it works

- Portrait-first. `Responsive.gameArea()` sizes the road from
  `LayoutBuilder`: full width, height capped at 62% of the screen
  (620px max) so HUD + controls fit below it on short phones.
- Breakpoints on the short side: <400px = small phone, >=600px =
  tablet. `SafeArea` everywhere; lane/jump/slide buttons never
  below 48px.
- Lane rows are fractions of the game area (38% / 58% / 78%),
  not fixed pixels — the same code works on 360px and 800px.
- Swipe AND buttons do the same actions, so the game is playable
  one-handed and without swipe.

## Performance — how it stays fast

- **Road is Flame canvas, not Flutter widgets.** Road, lanes,
  traffic, fares and the rickshaw are drawn as rects/circles on
  one canvas per frame. HUD widgets rebuild only when
  `RunController` notifies — never 60×/second, never `setState`
  in the loop.
- **Object pooling:** traffic / fares / power-ups come from a
  fixed pool of 24 entities. Spawning reuses an inactive entry;
  nothing is allocated per spawn and nothing is freed per frame
  (the same trick as Godot `road.gd` recycling segments).
- **Particles capped at 20**, pooled list, no allocation in the
  hot loop.
- **RepaintBoundary** around the `GameWidget`.
- **No image assets in v1** — everything is drawn shapes, so the
  APK stays small. Add a sprite atlas later if art arrives.
- **Game loop only runs while playing** (game created per screen).
- **Physics is simple on purpose:** jump arc + gravity in the
  Flame update, no Jolt needed for a 2D side view (Jolt stays
  in the Godot 3D project, where it belongs).

## Run / build

```bash
cd flutter
flutter pub get
flutter run            # debug on a plugged-in phone / emulator
flutter test           # state + spawner tests
flutter build apk --release        # test APK (see ../app.md, Flutter section)
flutter build appbundle --release  # AAB for Google Play
```

Full APK/AAB + Codemagic steps are in `../app.md` (Flutter section).
Codemagic: connect this repo, pick the Flutter workflow, point it
at `auto-rickshaw-rush/flutter/`.

## Status

Written, not compiled here — Flutter is not installed on the
workspace VM. First run on a machine with Flutter 3.22+ is
`flutter pub get && flutter run`. The logic in
`lib/game/runner_state.dart` and `lib/game/spawner.dart` has no
Flame dependency and its tests run with plain `flutter test`.

**Retention gate (from the research):** build Chai Stall Puzzle
first. Only launch this runner if its D1/D7 beats the puzzle in
the same test.
