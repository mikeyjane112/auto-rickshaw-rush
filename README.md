# Auto Rickshaw Rush

Indian **endless runner** — the second game, built **only with a real
twist**. The market research (6 Dec 2026) ranked a plain runner last:
Arcade downloads fell 17% year-on-year in Q3 2026, and the category
is owned by decade-old incumbents (Subway Surfers did 191m downloads
in 2025, 4bn+ lifetime; Temple Run, CookieRun). A "Subway Surfers
but in Mumbai" should not be built. This project exists so the
twisted version can be prototyped and tested — and killed quickly
if it does not beat the puzzle prototype on retention.

## The twist (pick one — do not build all three in v1)

1. **Player-created tracks** (Kooply Run model — the #1 new runner
   in Nov 2026 won on a level creator, not on running better):
   build / share your own runner track, challenge a friend to beat
   your distance on it.
2. **Party / competitive run, async:** CookieRun India added a
   16-player Party Run. The solo-feasible version is async —
   ghost runs, leaderboards, challenge-a-friend, not real-time
   multiplayer.
3. **Survivors-like upgrade meta:** collect power-ups each run,
   permanent upgrades between runs (new rickshaws, drivers,
   routes). A hybrid runner, not a pure runner.

Without one of these, this is a clone. With one, it has a reason
to exist. The twist is decided by playtesting, not by preference:
build the 2D prototype first (in Mugen, or as a 2D mode here),
and only spin out the 3D version if its D1/D7 beats the Chai Stall
Puzzle prototype in the same test.

## Core loop (60–120 second runs)

1. Your auto-rickshaw drives itself forward down an endless
   Mumbai street. Speed rises the longer you survive.
2. Swipe left / right to change lane (3 lanes), swipe up / tap
   to jump speed-breakers, swipe down to slide under barriers.
3. Dodge traffic (cars, buses, bikes), collect fares and chai
   tokens, chain **near-misses** for a combo multiplier.
4. One crash ends the run. Between runs, spend fares on new
   rickshaws, drivers and city routes (Marine Drive → Old Delhi
   → Chennai beach road).
5. The reason to return: a new route / unlock, and a friend's
   score to beat on a track you built.

See [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) for the full design,
retention gate, and scope lock.

## Tech choice: Godot 4 (3D)

- **Engine:** Godot 4.4+ (targets the 4.4 API surface; Jolt is
  built in from 4.4, default for new 3D projects in 4.6).
- **Language:** GDScript only in v1. No C#, no native plugins
  in v1 — except the two documented optional add-ons below.
- **Renderer:** `gl_compatibility` — low-end Android first.
  A polished 3D runner is the heaviest thing a solo dev can
  ship in India; Subway Surfers City is 208 MB and this game
  cannot afford that friction. Target <50 MB, test on a
  sub-₹10,000 Helio phone.
- **Why Godot, not Unity:** free, tiny, same engine as Chai Stall
  Puzzle, and Jolt / navigation are already built in. Unity is
  the alternative if 3D art / asset-store needs grow — it is a
  real option, not a default.
- **Flutter version:** there is now a complete Flutter + Flame
  **2D side-view** port in [`flutter/`](flutter/README.md) —
  same rules, same Garage/routes, responsive + performance-tuned.
  Pratik chose Flutter for both games on 6 Dec 2026 (one stack,
  native performance, Codemagic builds the APK/AAB). Flutter +
  Flame is 2D-only, so the Flutter version is a side-view runner;
  a proper 3D runner stays in this Godot project. Pick one stack
  per Play app, do not ship both under the same package name.

## Project layout

```
auto-rickshaw-rush/
├── project.godot          # Godot 4, 3D, Jolt Physics, portrait
├── icon.svg               # Placeholder icon (replace before shipping)
├── scenes/
│   └── main.tscn          # Main 3D scene: sun, camera, spawners by code
├── scripts/
│   ├── main.gd            # Startup + wiring
│   ├── rickshaw.gd        # Player: lanes, jump, slide, crash (Jolt)
│   ├── road.gd            # Endless road: recycled segments
│   ├── traffic.gd         # Traffic car / pedestrian (navigation)
│   ├── spawner.gd         # Spawns traffic, fares, obstacles by distance
│   ├── game_state.gd      # Speed, distance, fares, combo, best score
│   └── effects.gd         # Near-miss / crash FX hook (Effekseer, later)
├── data/
│   ├── routes.json        # City routes: Marine Drive, Old Delhi, Chennai
│   └── rickshaws.json     # Rickshaw / driver upgrades
├── docs/
│   ├── GAME_DESIGN.md     # Full game design + retention gate
│   └── THIRD_PARTY_REPOS.md  # The 5 repos, verified — where they fit here
├── assets/
│   ├── models/            # 3D models go here (empty in skeleton)
│   └── audio/             # SFX / music go here (empty in skeleton)
├── CODE_VIEWING.md        # View/edit in a browser (VS Code Web)
└── README.md
```

## Building the app (APK / AAB)

See [app.md](app.md) — step-by-step, in plain language: what to
install (Godot 4.6/4.7, export templates, Android SDK, JDK 17,
keystore), how to run it on desktop, how to export a debug APK
for testing, how to export a signed AAB for Google Play, and
internal testing in Play Console. Optimisation notes are in
[docs/OPTIMISATION.md](docs/OPTIMISATION.md). No APK/AAB was
built here — Godot is not installed on this workspace VM.
Build this game second — the puzzle is the retention test.

## How to open it

1. Install **Godot 4.4 or later** (https://godotengine.org/download).
2. Open Godot → **Import** → pick this folder → **Import & Edit**.
3. Press **F5** to run the main scene.
4. Godot is **not** installed on the workspace VM this was created
   on, so the project has not been opened in the editor yet.

## The 5 repos — where they actually fit here

Full verification, URLs, licences and Godot compatibility:
[docs/THIRD_PARTY_REPOS.md](docs/THIRD_PARTY_REPOS.md).

| Repo | In this 3D runner? |
|---|---|
| [Jolt Physics](https://github.com/jrouwe/JoltPhysics) | **Yes — already built in.** `3d/physics_engine="Jolt Physics"` in `project.godot`. Rickshaw / traffic collisions, crash tumbles. Do not clone the repo. |
| [Terrain3D](https://github.com/TokisanGames/Terrain3D) | **Maybe.** Mumbai street landscape, Godot 4.5–4.8+ (v1.1.0). A runner needs a long corridor, not 65 km of open terrain — weigh it before installing. |
| [Effekseer](https://github.com/effekseer/Effekseer) + [EffekseerForGodot4](https://github.com/effekseer/EffekseerForGodot4) | **Yes, later.** Near-miss sparks, crash explosions, dust, monsoon rain. Godot 4.3+ (latest 1.80.2 needs 4.6+). Not installed in v1 — built-in `GPUParticles3D` first. |
| [Voxel Tools](https://github.com/Zylann/godot_voxel) | **No, unless destructible obstacles are added.** 3D volumetric terrain, Godot 4.4.1+ (GDExtension). A deliberate scope decision, not a default. |
| [Recast Navigation](https://github.com/recastnavigation/recastnavigation) | **Yes — via Godot's built-in navigation.** Godot 4 bakes navmeshes with Recast internally (`NavigationServer3D`, `NavigationAgent3D`). Do not clone the C++ repo. Traffic / crowd pathfinding. |

## Status

Skeleton only — **not a playable game yet.** Rickshaw movement,
road recycling, traffic spawning and scoring are clean, commented
GDScript; there are no 3D models, no track creator, no party mode,
no save system, no ads or IAP yet. That is deliberate: the next
step is a 2D prototype + the twist decision, then — only if the
retention test beats the puzzle — the 3D build.

## Relationship to Chai Stall Puzzle

Build **Chai Stall Puzzle first** (`../chai-stall-puzzle/`).
It is the #1 recommendation, 2–3 months to a polished MVP, and
the retention test that decides whether this runner ever gets
a 3D build. This repo is the second bet, not a parallel full
build. Do not split a solo dev across both at once.

## Next steps (after pushing to GitHub)

See [CODE_VIEWING.md](CODE_VIEWING.md). To push:

```bash
git remote add origin https://github.com/<your-username>/auto-rickshaw-rush.git
git push -u origin main
```

Do **not** push any password, token, keystore or `.env` file.
