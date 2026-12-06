# The 5 repos from the Instagram reel — verified, runner edition

Same 5 repos as in Chai Stall Puzzle
(`../chai-stall-puzzle/docs/THIRD_PARTY_REPOS.md`), verified
6 Dec 2026. The difference here is fit: this is a 3D game, so
four of the five finally earn their place. One still does not.

## 1. Jolt Physics — YES, already built in

- **URL:** https://github.com/jrouwe/JoltPhysics
- **What:** C++ multi-core rigid-body physics + collision
  library, MIT licence. Used in **Horizon Forbidden West**
  and **Death Stranding 2**.
- **Godot:** Jolt was an experimental option in Godot 4.4 and
  is **built into Godot as the default 3D physics engine for
  new projects from Godot 4.6**. The old standalone extension
  (`godot-jolt/godot-jolt`) is in maintenance mode.
- **In this game:** **Yes.** Set in `project.godot`:
  `3d/physics_engine="Jolt Physics"`. Rickshaw driving,
  traffic collisions, crash tumbles, jumping speed-breakers.
  **Do not clone `jrouwe/JoltPhysics` into the project.**
  Godot already ships it; cloning the C++ library yourself
  would be re-implementing the engine.
- **Code:** `scripts/rickshaw.gd` uses `CharacterBody3D`
  (player movement without full rigid-body simulation) plus
  Jolt collision shapes. Switch to `RigidBody3D` only if the
  crash tumble needs full simulation.

## 2. Terrain3D — MAYBE, question it first

- **URL:** https://github.com/TokisanGames/Terrain3D
- **What:** High-performance editable terrain for Godot 4,
  C++ GDExtension, MIT. 64×64 m to 65.5×65.5 km, sculpting,
  painting, trees/grass.
- **Godot:** Godot 4 only. v1.1.0 supports **Godot 4.5–4.8+**;
  v1.0.2 supports 4.4–4.7. Install from AssetLib or the
  release zip, matching the Godot version.
- **In this game:** **Maybe.** It can build the Mumbai street
  landscape — ground, pavements, parks beside the road. But
  a runner needs a long *corridor*, not 65 km of open terrain.
  A hand-built road + building kit may be smaller, faster and
  cheaper than a full terrain system. Decide after the 2D
  prototype: if the 3D version needs real landscape, install
  it then, from AssetLib, at the matching version. Do not
  install it "because the reel said so".
- **Code:** would live in `addons/terrain_3d/` (not present
  in this skeleton) and feed `scripts/road.gd`.

## 3. Effekseer — YES, later

- **URLs:**
  - Editor / core: https://github.com/effekseer/Effekseer
  - Godot 4 plugin: https://github.com/effekseer/EffekseerForGodot4
- **What:** Particle-effect editor + runtimes, MIT. Tool
  v1.80.8 (Oct 2026). The main repo is the editor; the Godot
  runtime is `EffekseerForGodot4`.
- **Godot:** Plugin needs **Godot 4.3+** (1.70e.6+); 1.70e.10
  needs 4.4+; 1.80.2 needs **Godot 4.6+**. Supports 2D and 3D
  (`EffekseerEmitter` / `EffekseerEmitter2D`).
- **In this game:** **Yes, after v1.** Near-miss sparks,
  crash explosions, dust kicked up by the rickshaw, monsoon
  rain. This is the reel's "explosions / magic / combat
  effects" use case, for real. **Not installed in the
  skeleton** — `scripts/effects.gd` starts with Godot's
  built-in `GPUParticles3D` and documents the swap point.
  Add Effekseer only when built-in particles are not enough,
  and only at a version matching the Godot version in use.

## 4. Voxel Tools — NO, unless destructible obstacles

- **URL:** https://github.com/Zylann/godot_voxel
- **What:** C++ volumetric 3D terrain for Godot 4, MIT.
  Real-time editable terrain with overhangs, caves, tunnels.
- **Godot:** Godot 4. Module edition = custom Godot build
  (prebuilt `Godot 4.4.1 + Voxel Tools 1.4.1` releases).
  GDExtension edition works with official builds on
  **4.4.1+**, less tested.
- **In this game:** **No, by default.** A runner does not
  need a voxel world. The *only* case that changes this is
  a deliberate feature: destructible obstacles / tunnels
  you can smash through. That is a scope decision with a
  cost (custom build or less-tested GDExtension, more QA),
  not a default install. Note it, don't install it.

## 5. Recast Navigation — YES, via Godot's built-in navigation

- **URL:** https://github.com/recastnavigation/recastnavigation
- **What:** Industry-standard C++ navmesh toolset, zlib
  licence. `Recast/` builds the navmesh, `Detour/` does
  runtime pathfinding, `DetourCrowd/` does crowd simulation.
  Unreal's navmesh is built on it.
- **Godot:** **Do not add this repo to a Godot project.**
  Godot 4 already bakes navmeshes with Recast internally.
  The Godot-native way in is `NavigationRegion3D` +
  `NavigationMesh` + `NavigationAgent3D` +
  `NavigationServer3D` (with RVO avoidance built in).
- **In this game:** **Yes, that way.** Traffic cars and
  pedestrians finding their way around the street, and
  crowd avoidance at crossings. `scripts/traffic.gd`
  uses `NavigationAgent3D` — the Recast/Detour work
  happens underneath, inside Godot.
- **Do not** clone the C++ repo to "use Recast in Godot".
  That is re-implementing what the engine ships.

## Summary table

| Repo | Licence | Godot | In this runner |
|---|---|---|---|
| Jolt Physics | MIT | Built into 4.6+ (3D) | Yes — already on, in project.godot |
| Terrain3D | MIT | 4.4–4.8+ (by version) | Maybe — corridor, not open world |
| Effekseer (+ Godot 4 plugin) | MIT | 4.3+ (plugin) | Yes, later — near-miss / crash FX |
| Voxel Tools | MIT | 4.4.1+ (GDExtension) | No — only if destructible obstacles |
| Recast Navigation | zlib | Built into Godot 4 navmesh | Yes, via built-in NavigationServer3D |

## The reel's claim, checked (runner edition)

"Give Claude Code these repos and it builds AAA-style games"
is still marketing. What is true here is narrower and more
useful: Jolt and Recast are *already inside Godot* — you get
AAA-grade physics and navigation by picking them in Project
Settings, not by cloning repos. Terrain3D and Effekseer are
real add-ons worth installing *when the game needs them*,
at matching versions. Voxel Tools is a solution looking for
a problem in this game. The game is still made by the loop,
the twist and the retention test — not by the repo list.
