# Auto Rickshaw Rush — Game Design

## Concept

You are an auto-rickshaw driver in Mumbai. The street never ends,
the traffic never stops, and one crash ends the run. The fantasy
is not "drive fast" — it is "thread the gap nobody else would
thread, and get paid for it".

Theme: Mumbai streets — Marine Drive, Old Delhi lanes, Chennai
beach road. Yellow/black rickshaws, buses, bikes, monsoon rain,
chai stalls on the pavement, festival banners. Colourful, noisy,
instantly readable. No words needed in the core loop.

## Core loop

1. The rickshaw auto-drives forward. Speed starts slow and rises
   with distance (`scripts/game_state.gd`).
2. **3 lanes.** Swipe left / right to change lane, swipe up to
   jump speed-breakers, swipe down to slide under barriers.
   One input, one action, no virtual joystick.
3. **Traffic** (`scripts/traffic.gd`, `scripts/spawner.gd`):
   cars, buses and bikes spawn ahead in lanes, at speeds that
   vary by vehicle. Pedestrians cross at crossings — they
   pathfind with Godot's built-in navigation (Recast underneath),
   they do not just walk in straight lines.
4. **Fares and chai tokens** spawn in lanes. Collecting them is
   the risk/reward: the best fare line is usually the most
   dangerous lane.
5. **Near-miss combo:** passing a vehicle within a small margin
   without crashing chains a combo multiplier (×2, ×3, …).
   The combo is the clip moment — a near-miss is made for
   10-second Reels/TikTok. A crash resets it to zero.
6. **One crash ends the run.** Distance + fares + best combo =
   the score. Between runs, spend fares on new rickshaws,
   drivers and routes (`data/rickshaws.json`, `data/routes.json`).
7. **The twist (choose one in v1, see README):** player-created
   tracks, async party / ghost runs, or a survivors-like upgrade
   meta. The twist is the game; the running is the wrapper.

## Controls

- Swipe left / right: change lane (snappy, ~0.15 s).
- Swipe up / tap: jump (speed-breakers, low barriers).
- Swipe down: slide (overhead barriers, banners).
- No tilt controls in v1. No brake button — speed is the game.

## Difficulty

- Speed, traffic density and obstacle variety rise with distance.
- Early: wide gaps, slow traffic, fares in the open lane.
- Later: buses block two lanes, bikes weave, monsoon rain
  reduces visibility (an effect, not a difficulty lie — the
  gaps stay fair).
- First run must last 30–60 seconds. If the average first run
  is under 20 seconds, the spawn is too cruel — fix it before
  adding anything else.

## Retention gate — same gate as the puzzle, same honesty

- **D1 < 25%** → fix the first 90 seconds or kill it.
- **D1 30–40% and D7 ≥ 10%** → good enough to scale.
- **Runners make 63% of their Day-60 ad revenue on Day 1**
  (AppsFlyer) — almost no long tail without a meta layer.
  That is why the upgrade meta / track creator is not a
  "nice extra": without it, paid user acquisition never pays
  back. Do not buy users before the gate passes.
- **Test against the puzzle, not in isolation.** Build the
  2D prototype first, measure D1/D7 in the same 50–100-person
  test as Chai Stall Puzzle, and let the numbers decide.

## Economy

- **Fares:** the soft currency. Earned per run, spent on
  rickshaws / drivers / routes. Offline earnings do not apply
  here — this is not an idle game.
- **Chai tokens:** the hard-ish currency. Earned by near-miss
  combos and daily challenges. Spent on cosmetics and continues.
- **Monetisation (only after the gate):** rewarded video
  (continue once per run, 2× fares), interstitials between
  runs only, remove-ads ₹99–₹199, skins. No pay-to-win, no
  energy wall, no real-money gaming (banned in India, 2025 Act).

## Technical constraints (India-first)

- Download **<50 MB** if 3D (stretch target — 3D art is the
  risk; if it cannot fit, cut art, not the target). Install
  <200 MB. Offline-first: runs without data, syncs later.
- Runs on 2–3 GB RAM, Helio G-series, `gl_compatibility`.
  3D perf on low-end phones is the #1 technical risk in this
  project. Budget a full month for low-end perf / QA if the
  3D version goes ahead — that is not padding, it is the job.
- No text in the core loop; localise store / menus only
  (Hindi first, then Tamil / Telugu / Bengali).
- Price IAP in rupees, UPI-friendly.

## The 5 repos in this game (summary — full notes in THIRD_PARTY_REPOS.md)

- **Jolt:** already built into Godot. Rickshaw physics,
  collisions, crash tumbles. Nothing to install.
- **Terrain3D:** optional. Street landscape if 3D. A corridor,
  not an open world — question whether it earns its megabytes.
- **Effekseer:** later. Near-miss sparks, crash, dust, rain.
  Built-in `GPUParticles3D` first.
- **Recast:** via Godot's built-in `NavigationServer3D`.
  Traffic / pedestrian pathfinding and crowd avoidance.
  Nothing to clone.
- **Voxel Tools:** no, unless destructible obstacles are a
  deliberate, scoped feature. Do not install by default.

## Scope lock for v1 (if the 3D version is approved)

One city (Mumbai, one route). Three rickshaws. One twist
(track creator *or* async party *or* upgrade meta — pick one).
Daily challenge. Rewarded video + remove-ads. **That is all.**
No real-time multiplayer, no open world, no story mode.

## Risks (honest)

1. Direct comparison to Subway Surfers / CookieRun on quality
   and content — lose, unless the twist is genuinely the game.
2. Highest art / perf cost of the three concepts for the
   lowest retention. 3D scope creep (city, traffic AI,
   characters) can easily become 6+ months solo.
3. Paid UA is uneconomic for a no-meta runner (CPI > LTV).
4. Cloning risk is maximal: "Subway Surfers but in Mumbai"
   will be compared directly, unfavourably, on the store page.
