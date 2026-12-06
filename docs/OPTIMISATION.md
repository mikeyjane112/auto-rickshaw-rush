# Optimisation — Auto Rickshaw Rush

Target device: sub-$150 Android phone, MediaTek Helio G-series,
2–3 GB RAM, 720p screen. Target: **download <40 MB, 60 fps
(30 fps minimum, no stutter), no crash, playable offline.**

A 3D runner is the heaviest game of the two. Everything below
is about keeping it light enough for the phones that actually
download games in India. If it cannot hold fps on a Helio phone,
cut visuals before you cut gameplay.

## What changed (6 Dec 2026) and why

| Change | Where | Why |
|---|---|---|
| `textures/vram_compression/import_etc2_astc=true` | `project.godot` → `[rendering]` | **Required for Android export** — Godot refuses to export to Android without it. Also the main size win: textures are stored compressed in GPU memory (ETC2/ASTC) instead of raw. |
| `anti_aliasing/quality/msaa_3d=0`, `screen_space_aa=0` | `project.godot` → `[rendering]` | No anti-aliasing in 3D. On a fast-moving runner at 720p it costs a lot of GPU time on Helio phones, and motion hides the jaggies. Turn it back on only if a low-end test phone holds 60 fps with it — measure first. |
| `textures/default_texture_filter=1` (Linear) | `project.godot` → `[rendering]` | Smooth textures without anisotropic filtering (the expensive one). |
| `window/size/stretch/mode="canvas_items"`, `stretch/aspect="expand"` | `project.godot` → `[display]` | One 720×1280 design size, fills tall / short / notched phones instead of black bars. HUD stays readable. |
| `window/energy_saving/keep_screen_on=true` | `project.godot` → `[display]` | Screen must not sleep mid-run. |
| `input_devices/pointing/emulate_touch_from_mouse=true`, `emulate_mouse_from_touch=true` | `project.godot` → `[input_devices]` | Test swipe / tap with a mouse on desktop; touch works the same on a phone. Zero cost on device. |
| Android export preset | `export_presets.cfg` | One preset, `Android`. Gradle build ON (needed for AAB), arm64-v8a only, min SDK 24, target SDK 36 (check the current Play requirement on the day you upload). No extra permissions except Internet / network state. |
| Physics ticks left at 60, Jolt kept | `project.godot` → `[physics]` | Deliberately **not** lowered. At runner speed, 30 ticks makes collisions unreliable (cars pass through the rickshaw). Jolt is Godot's built-in 3D physics — do not clone the Jolt repo. |
| Shadows: none in v1 | `project.godot` → `[rendering]` (note) | One directional light, **no real-time shadows** in v1. Shadows are the single most expensive 3D feature on a Helio GPU. Use baked / fake blob shadows under the rickshaw and cars instead. Add real shadows only after a low-end phone proves it can hold fps. |

## What was NOT changed, and why

- **No 3D models were added or decimated** — the skeleton has no
  real models yet. When they land: keep every model low-poly
  (<2,000 triangles for a car, <1,000 for the rickshaw is a good
  starting point), one material per model where possible, no
  4K textures — 512×512 is usually enough at 720p.
- **No road-segment pooling change** — `scripts/road.gd` already
  recycles segments. Do not spawn a new road / car every frame
  and never free it; that is the classic runner memory leak.
  Reuse (pool) traffic cars and road pieces.
- **Terrain3D: not installed.** A runner needs a long corridor,
  not 65 km of open terrain. Weigh it before installing — it
  adds MBs and a GDExtension. See `docs/THIRD_PARTY_REPOS.md`.
- **Effekseer: not installed in v1.** Use Godot's built-in
  `GPUParticles3D` for dust / near-miss sparks first. Effekseer
  is the later swap, not the starting point.
- **Voxel Tools: not used.** Nothing here is destructible
  voxel terrain.
- **No ads / IAP plugins yet** — they add MBs and native
  libraries. Add them only after the retention gate passes.

## Size budget (aim for this, measure every export)

| Item | Budget |
|---|---|
| Total download (AAB, Play) | **<40 MB** (README said <50 MB earlier — 40 MB is the tighter target now, because a heavy runner is uninstalled fastest) |
| Godot engine + scripts (base, 3D) | ~18–22 MB (arm64 only — this is why armeabi-v7a is OFF) |
| Models + textures + audio | <15 MB — if it is bigger, decimate models and compress textures first |
| Install size on phone | <150 MB |

If the AAB is over 40 MB, check in this order: 1) did both
architectures get exported by mistake? 2) is there a big
uncompressed model / texture? 3) is a plugin bundled?

## What to test on a low-end phone (do not trust desktop fps)

1. **Install the debug APK** (see `app.md`) on a sub-₹10,000
   Helio phone with 2–3 GB RAM. Not a flagship, not an emulator.
2. **fps:** play 5 minutes, survive to high speed. Target
   60 fps, accept 30 fps minimum with no stutter or hitching
   when new road segments spawn. Hitches on spawn = pooling
   or loading problem, not a GPU problem.
3. **RAM:** `adb shell dumpsys meminfo` or Developer options →
   Memory. Target <250 MB while playing. If it climbs every
   minute, road / traffic pieces are being created and never
   freed — check `road.gd` and `spawner.gd`.
4. **Install size:** Settings → Apps → Auto Rickshaw Rush.
   Compare with the <40 MB download target.
5. **Battery / heat:** 15 minutes of play should not make the
   phone hot. 3D + 60 fps is the hottest combination here.
   If it overheats, cap the game at 30 fps on low-end phones
   before you ship — a smooth 30 is better than a hot 60.
6. **Crash / ANR:** crash into traffic, rotate the phone,
   press Home and come back, lock and unlock, take a phone
   call mid-run. No crash, no freeze. Check Play Console →
   Android Vitals after an internal test (see `app.md`).
7. **Offline:** aeroplane mode. The game must play fully.

## Not verified here

Godot is **not installed on this workspace VM**, so none of the
above was tested in the editor, and no APK/AAB was built here.
`export_presets.cfg` was written from the Godot 4 preset format
and the Play requirements checked on 6 Dec 2026 (target API 36,
16 KB page-size support needs Godot 4.5+ — use 4.6/4.7 stable,
see `app.md`). Open the project in Godot first: the editor
will validate the preset and tell you if a key is wrong for
your exact Godot version. Fix it there, do not guess.
