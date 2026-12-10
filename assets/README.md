# Auto Rickshaw Rush — Asset Set (regenerated 2026-12-10)

One consistent art direction across Godot, Flutter and the web preview:
**flat, bold, colourful Mumbai street style** — clean shapes, thick
outlines, no text inside any image (text in images comes out garbled;
the ₹ on the fare coin is drawn as vector strokes, not a font).

## Palette (shared by every asset)

| Role | Colour |
| --- | --- |
| Rickshaw yellow / amber | `#FFC400` / `#FF8F00` |
| Ink black | `#141414` |
| Cream | `#FFF3D6` |
| Road asphalt / brown | `#3E2723` / `#4E342E` |
| Lane yellow | `#FFD600` |
| Car blue | `#1565C0` |
| Bus green | `#2E7D32` |
| Truck red | `#C62828` |
| Barricade orange | `#FF6F00` |
| Shield cyan | `#00ACC1` |
| Magnet pink | `#E91E63` |
| Banner purple | `#6A1B9A` |

## Files

`sprites/*.svg` are the sources — and the textures. Godot 4 imports
SVG natively, so the Godot project preloads the `.svg` files
directly; the Flutter port decodes the same SVGs with
`flutter_svg` / `vector_graphics`. No PNGs live in the repo:
the GitHub snapshot push only carries UTF-8 text files, so
binary PNGs cannot be pushed that way.

PNG exports (for stores, thumbnails, or any raster need) are
generated on demand from the SVGs:

```
cd assets/tools
npm install        # installs @resvg/resvg-js (once)
npm run render     # writes PNGs to ../sprites/png/
```

Vehicles render at 480px wide, pickups/icons at 256px,
backgrounds at 1200px, road tile at 480px.

## Sprites

| File | Use |
| --- | --- |
| `rickshaw-yellow-black.svg` | Player, Yellow-Black Classic (default) |
| `rickshaw-green-cream.svg` | Player, Green-Cream Deluxe (Garage) |
| `rickshaw-festival.svg` | Player, Festival Special (Garage) |
| `car.svg` / `bus.svg` / `truck.svg` | Traffic, faces left (oncoming) |
| `taxi.svg` / `scooter.svg` / `tempo.svg` | More traffic — kaali-peeli taxi, scooter + rider, goods tempo |
| `barricade.svg` | Obstacle — change lane |
| `pothole.svg` | Obstacle — jump it |
| `banner.svg` | Obstacle — slide under it |
| `coin.svg` | Fare pickup (₹) |
| `shield.svg` / `magnet.svg` | Power-ups (Garage: Shield Chassis, Fare Magnet) |
| `road-tile.svg` | Godot road segment texture |
| `bg-marine-drive.svg` | Route: Marine Drive, Mumbai (canonical: sunset) |
| `bg-old-delhi.svg` | Route: Old Delhi lanes (canonical: day) |
| `bg-chennai-beach.svg` | Route: Chennai beach road (canonical: day) |
| `bg-jaipur-pink.svg` | Route: Jaipur Pink City (canonical: day) |
| `bg-<route>-day.svg` / `-sunset.svg` / `-night.svg` | Time-of-day variants — 12 backgrounds across 4 routes. Same composition, different light; generated from the base files by `assets/tools/gen-variants.py` (exact colour swaps, re-run it after editing a base). |
| `icon-play.svg` / `icon-garage.svg` / `icon-route.svg` | Menu / Garage / route icons |

## Where they are wired

- **Godot:** `scripts/rickshaw.gd` (Sprite3D, paint variant —
  preloads the `.svg` directly), `scripts/traffic.gd`
  (Sprite3D by kind — car/bus/truck/taxi/scooter/tempo),
  `scripts/road.gd` (road texture + route backdrop, swapped
  per route AND per time of day via `set_route()` /
  `set_time_of_day()`), `scripts/spawner.gd` (traffic mix),
  `scripts/main.gd` (swipe / tap / keyboard input).
  `project.godot` uses orientation sensor + stretch expand,
  so portrait and landscape both fill the screen.
- **Flutter:** `flutter/lib/game/runner_game.dart` decodes the
  SVGs with `vector_graphics` `loadPicture` and draws them
  with `canvas.drawPicture`; menu icons are `SvgPicture`
  widgets. SVGs live in `flutter/assets/sprites/` (copies of
  the sources above) and are declared in `pubspec.yaml`.
  Flat-shape drawing stays as the fallback if a picture
  fails to load. Time of day lives in `RunController`
  (`selectTimeOfDay`); the home screen has a Day/Sunset/Night
  picker, a Drivers picker, and a banked-fares / best-distance
  stats row. The game screen reflows in landscape (road left,
  controls in a side column) and shrinks chip text on 320px
  phones.
- **Web preview:** the artifact inlines the same SVG art (single-file
  build), so the preview matches the repo assets.
