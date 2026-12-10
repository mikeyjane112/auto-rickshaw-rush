import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:vector_graphics/vector_graphics.dart';
import 'run_controller.dart';
import 'runner_state.dart';
import 'spawner.dart';

/// Flame game for Auto Rickshaw Rush — 2D side view.
///
/// The Godot version is 3D; this Flutter port is deliberately 2D:
/// Flutter + Flame is 2D-only, and a 2D side-runner is the version
/// that can actually ship from this stack. The rules are the same
/// as Godot: 3 lanes, jump, slide, never block all 3 lanes, speed
/// ramps 12 → 32 m/s, near-miss combo capped at ×8.
///
/// Lanes are 3 horizontal rows. The rickshaw sits at ~18% from
/// the left; the world moves right → left. Jump = a vertical arc,
/// slide = ducking under a banner. Potholes must be jumped,
/// banners must be slid under, vehicles must be dodged by lane.
///
/// Performance:
/// - The road is drawn from the regenerated SVG sprite set
///   (assets/sprites/*.svg, see ../../assets/README.md) —
///   flat bold Mumbai street style, one set for Godot,
///   Flutter and the web preview. SVGs are decoded once in
///   [onLoad] into [PictureInfo] and blitted with
///   canvas.drawPicture per frame. If a picture fails to
///   load, the world falls back to the old flat-shape
///   drawing, so a missing asset can never blank the game.
/// - Obstacles / fares / power-ups come from fixed pools
///   (max 24 live entities). Spawning reuses an inactive entry;
///   nothing is allocated per spawn and nothing is freed per
///   frame — the classic runner pooling trick from Godot road.gd.
/// - Particles capped at 20. No setState in the loop; the HUD
///   reads [RunController] via ListenableBuilder.
class RunnerGame extends FlameGame {
  RunnerGame(this.controller);

  final RunController controller;
  late final _World world;

  /// Decoded SVG pictures by file key (e.g. 'car',
  /// 'bg-marine-drive'). Missing keys mean that picture
  /// failed to load — render falls back to flat shapes
  /// for that entity.
  final Map<String, PictureInfo> pictures = {};

  /// 0 = top lane, 1 = middle, 2 = bottom.
  int lane = 1;
  double jumpOffset = 0; // 0 = on ground, >0 = in the air (px up)
  double _jumpVelocity = 0;
  bool isSliding = false;
  double _slideTimer = 0;

  static const double _gravity = 1400; // px/s^2
  static const double _jumpSpeed = 620; // px/s

  void moveLeft() {
    if (lane > 0) lane--;
  }

  void moveRight() {
    if (lane < 2) lane++;
  }

  void jump() {
    if (jumpOffset == 0 && !isSliding) _jumpVelocity = _jumpSpeed;
  }

  void slide() {
    if (jumpOffset == 0 && !isSliding) {
      isSliding = true;
      _slideTimer = 0.7; // same as Godot rickshaw.gd SLIDE_TIME
    }
  }

  @override
  Future<void> onLoad() async {
    // Decode the regenerated SVG set once. Each load is
    // guarded: a missing file leaves that key out and the
    // world draws the old flat shape instead — never a
    // crash, never blank.
    const names = [
      'rickshaw-yellow-black',
      'rickshaw-green-cream',
      'rickshaw-festival',
      'car',
      'bus',
      'truck',
      'taxi',
      'scooter',
      'tempo',
      'barricade',
      'pothole',
      'banner',
      'coin',
      'shield',
      'magnet',
      'bg-marine-drive',
      'bg-marine-drive-day',
      'bg-marine-drive-night',
      'bg-old-delhi',
      'bg-old-delhi-sunset',
      'bg-old-delhi-night',
      'bg-chennai-beach',
      'bg-chennai-beach-sunset',
      'bg-chennai-beach-night',
      'bg-jaipur-pink',
      'bg-jaipur-pink-sunset',
      'bg-jaipur-pink-night',
    ];
    for (final name in names) {
      try {
        pictures[name] = await loadPicture(
          AssetBytesLoader('assets/sprites/$name.svg'),
          null,
        );
      } catch (_) {
        // Fallback drawing covers this picture (see _World).
      }
    }
    world = _World(controller, this);
    add(world);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!controller.state.isRunning) return;
    // Jump physics (arc) + slide timer — fixed, cheap, no Jolt
    // needed for a 2D side view.
    if (_jumpVelocity != 0 || jumpOffset > 0) {
      _jumpVelocity -= _gravity * dt;
      jumpOffset = math.max(0, jumpOffset + _jumpVelocity * dt);
      if (jumpOffset == 0) _jumpVelocity = 0;
    }
    if (isSliding) {
      _slideTimer -= dt;
      if (_slideTimer <= 0) isSliding = false;
    }
  }
}

enum _Kind { car, bus, truck, taxi, scooter, tempo, barricade, pothole, banner, fare, shield, magnet }

class _Entity {
  _Entity();
  bool active = false;
  _Kind kind = _Kind.car;
  int lane = 1;
  double x = 0;
  bool nearMissReported = false;
}

class _World extends PositionComponent {
  _World(this.controller, this.game);

  final RunController controller;
  final RunnerGame game;
  final Spawner _spawner = Spawner();
  final _rng = math.Random();

  // Fixed pools — see class doc. 24 is enough: at max speed and
  // minimum spawn interval (~0.7s) at most ~12 are on screen.
  final List<_Entity> _pool =
      List.generate(24, (_) => _Entity());
  final List<Offset> _sparks = [];

  static const double _pxPerMetre = 18;

  double get _speedPx => controller.state.speed * _pxPerMetre;

  double laneY(int lane, Vector2 size) {
    // 3 rows in the lower 60% of the game area.
    final top = size.y * 0.38;
    final gap = size.y * 0.20;
    return top + lane * gap;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
    position = Vector2.zero();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final state = controller.state;
    if (!state.isRunning) return;
    state.tick(dt);

    // Spawn waves from the distance-driven spawner.
    final wave = _spawner.update(dt, state.distance, controller.route.trafficDensity);
    if (wave != null) _spawnWave(wave);

    final rickshawX = size.x * 0.18;
    final rickshawY = laneY(game.lane, size) - game.jumpOffset;
    final rickshawHalf = size.y * 0.045;

    for (final e in _pool) {
      if (!e.active) continue;
      e.x -= _speedPx * dt * (e.kind == _Kind.fare ? 1.0 : 0.9);
      // Magnet: fares drift towards the rickshaw.
      if (e.kind == _Kind.fare && controller.magnetActive) {
        final target = laneY(game.lane, size);
        final ey = laneY(e.lane, size);
        if ((ey - target).abs() > 2) {
          e.lane = (ey > target) ? e.lane - 1 : e.lane + 1;
        }
      }
      final ey = laneY(e.lane, size);
      final dx = (e.x - rickshawX).abs();
      final dy = (ey - rickshawY).abs();
      final hitX = dx < size.x * 0.06;
      final hitY = dy < rickshawHalf + size.y * 0.03;

      if (e.kind == _Kind.fare && hitX && hitY) {
        e.active = false;
        controller.onFare();
        continue;
      }
      if ((e.kind == _Kind.shield || e.kind == _Kind.magnet) &&
          hitX &&
          hitY) {
        e.active = false;
        if (e.kind == _Kind.shield) controller.shieldActive = true;
        if (e.kind == _Kind.magnet) controller.magnetActive = true;
        continue;
      }
      // Crash rules: pothole needs a jump, banner needs a slide,
      // vehicles/barricades need a different lane.
      final airborne = game.jumpOffset > size.y * 0.04;
      var crash = false;
      if (hitX && hitY) {
        switch (e.kind) {
          case _Kind.pothole:
            crash = !airborne;
          case _Kind.banner:
            crash = !game.isSliding;
          case _Kind.car:
          case _Kind.bus:
          case _Kind.truck:
          case _Kind.taxi:
          case _Kind.scooter:
          case _Kind.tempo:
          case _Kind.barricade:
            crash = true;
          case _Kind.fare:
          case _Kind.shield:
          case _Kind.magnet:
            break;
        }
      }
      if (crash) {
        e.active = false;
        if (controller.shieldActive) {
          controller.shieldActive = false; // shield absorbs one crash
          _burst(rickshawX, rickshawY);
        } else {
          controller.endRun();
          return;
        }
      }
      // Near-miss: a vehicle passed the rickshaw in an adjacent
      // lane without crashing — chains the combo (max ×8).
      if (!e.nearMissReported &&
          e.x < rickshawX &&
          (e.kind == _Kind.car ||
              e.kind == _Kind.bus ||
              e.kind == _Kind.truck ||
              e.kind == _Kind.taxi ||
              e.kind == _Kind.scooter ||
              e.kind == _Kind.tempo) &&
          (e.lane - game.lane).abs() == 1) {
        e.nearMissReported = true;
        controller.onNearMiss();
        _burst(rickshawX, rickshawY);
      }
      if (e.x < -80) e.active = false; // recycle to the pool
    }

    // Sparks drift up and fade out: remove any that left the
    // game area, and cap the list at 20 (never mutate a list
    // while iterating it).
    for (var i = 0; i < _sparks.length; i++) {
      _sparks[i] = _sparks[i] + const Offset(0, -40 * dt);
    }
    _sparks.removeWhere((s) => s.dy < -10);
    while (_sparks.length > 20) {
      _sparks.removeAt(0);
    }
  }

  void _spawnWave(SpawnWave wave) {
    final x = size.x + 40;
    // Traffic mix (same weights as Godot spawner.gd): cars are
    // common, buses and trucks rarer, taxis and scooters
    // everywhere, tempos on delivery runs.
    const kinds = [
      _Kind.car, _Kind.car, _Kind.car,
      _Kind.bus, _Kind.truck,
      _Kind.taxi, _Kind.taxi,
      _Kind.scooter, _Kind.tempo,
    ];
    for (final lane in wave.blockedLanes) {
      final e = _take();
      if (e == null) return;
      e.kind = kinds[_rng.nextInt(kinds.length)];
      e.lane = lane;
      e.x = x;
    }
    if (wave.hasPothole) {
      final e = _take();
      if (e != null) {
        e.kind = _Kind.pothole;
        e.lane = wave.freeLane;
        e.x = x + 120;
      }
    }
    if (wave.hasBanner) {
      final e = _take();
      if (e != null) {
        e.kind = _Kind.banner;
        e.lane = wave.freeLane;
        e.x = x + 220;
      }
    }
    if (wave.hasFare) {
      final e = _take();
      if (e != null) {
        e.kind = _Kind.fare;
        e.lane = wave.freeLane;
        e.x = x + 60;
      }
    }
  }

  _Entity? _take() {
    for (final e in _pool) {
      if (!e.active) {
        e.active = true;
        e.nearMissReported = false;
        return e;
      }
    }
    return null; // pool full — skip this spawn, never allocate
  }

  void _burst(double x, double y) {
    for (var i = 0; i < 6 && _sparks.length < 20; i++) {
      _sparks.add(Offset(x + i * 6 - 15, y));
    }
  }

  /// Picture for an entity kind, or null to fall back to
  /// flat-shape drawing (picture failed to load).
  PictureInfo? _pictureFor(_Kind kind) => switch (kind) {
        _Kind.car => game.pictures['car'],
        _Kind.bus => game.pictures['bus'],
        _Kind.truck => game.pictures['truck'],
        _Kind.taxi => game.pictures['taxi'],
        _Kind.scooter => game.pictures['scooter'],
        _Kind.tempo => game.pictures['tempo'],
        _Kind.barricade => game.pictures['barricade'],
        _Kind.pothole => game.pictures['pothole'],
        _Kind.banner => game.pictures['banner'],
        _Kind.fare => game.pictures['coin'],
        _Kind.shield => game.pictures['shield'],
        _Kind.magnet => game.pictures['magnet'],
      };

  /// Draw a picture centred at (cx, cy), width w, keeping its
  /// aspect ratio. [squashY] flattens it (slide pose).
  void _drawPicture(
    Canvas canvas,
    PictureInfo info,
    double cx,
    double cy,
    double w, {
    double squashY = 1.0,
  }) {
    final size = info.size;
    final h = w * size.height / size.width * squashY;
    canvas.save();
    canvas.translate(cx - w / 2, cy - h / 2);
    canvas.scale(w / size.width, h / size.height);
    canvas.drawPicture(info.picture);
    canvas.restore();
  }

  /// Route background, fit to the game width and anchored at
  /// the top (sky + skyline show; the flat road rect below
  /// covers the image's own road strip).
  void _drawBackground(Canvas canvas, PictureInfo info) {
    final size = info.size;
    final h = size.x * size.height / size.width;
    canvas.save();
    canvas.scale(size.x / size.width, h / size.height);
    canvas.drawPicture(info.picture);
    canvas.restore();
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint();
    final palette = controller.route.palette;
    // Background: route art for the chosen time of day if
    // loaded, else the flat sky colour.
    final bg = game.pictures[controller.route
        .backgroundAssetFor(controller.timeOfDay)
        .split('/')
        .last
        .replaceAll('.svg', '')];
    if (bg != null) {
      _drawBackground(canvas, bg);
    } else {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.x, size.y),
        Paint()..color = Color(palette.$1),
      );
    }
    // Road.
    canvas.drawRect(
      Rect.fromLTWH(0, size.y * 0.32, size.x, size.y * 0.62),
      Paint()..color = Color(palette.$2),
    );
    // Lane dashes.
    paint.color = Colors.white.withOpacity(0.5);
    for (var lane = 0; lane < 3; lane++) {
      final y = laneY(lane, size);
      for (var x = 0.0; x < size.x; x += 48) {
        canvas.drawRect(Rect.fromLTWH(x, y + size.y * 0.09, 24, 3), paint);
      }
    }
    // Entities — sprite if loaded, flat shape as fallback.
    for (final e in _pool) {
      if (!e.active) continue;
      final y = laneY(e.lane, size);
      final w = size.x * 0.09;
      final h = size.y * 0.07;
      final rect = Rect.fromCenter(
        center: Offset(e.x, y),
        width: w,
        height: h,
      );
      final picture = _pictureFor(e.kind);
      if (picture != null) {
        // Picture widths per kind (fractions of game width).
        final sw = switch (e.kind) {
          _Kind.car => size.x * 0.17,
          _Kind.bus => size.x * 0.22,
          _Kind.truck => size.x * 0.21,
          _Kind.taxi => size.x * 0.17,
          _Kind.scooter => size.x * 0.13,
          _Kind.tempo => size.x * 0.20,
          _Kind.barricade => size.x * 0.12,
          _Kind.pothole => size.x * 0.11,
          _Kind.banner => size.x * 0.22,
          _Kind.fare => size.x * 0.07,
          _Kind.shield => size.x * 0.07,
          _Kind.magnet => size.x * 0.07,
        };
        // Pothole sits on the road line, banner hangs above it.
        final sy = switch (e.kind) {
          _Kind.pothole => y + h * 0.35,
          _Kind.banner => y - h * 0.35,
          _ => y,
        };
        _drawPicture(canvas, picture, e.x, sy, sw);
        continue;
      }
      paint.color = switch (e.kind) {
        _Kind.car => const Color(0xFF1565C0),
        _Kind.bus => const Color(0xFF2E7D32),
        _Kind.truck => const Color(0xFFC62828),
        _Kind.taxi => const Color(0xFF212121),
        _Kind.scooter => const Color(0xFF00838F),
        _Kind.tempo => const Color(0xFFECEFF1),
        _Kind.barricade => const Color(0xFFFF6F00),
        _Kind.pothole => const Color(0xFF212121),
        _Kind.banner => const Color(0xFF6A1B9A),
        _Kind.fare => const Color(0xFFFFD600),
        _Kind.shield => const Color(0xFF00ACC1),
        _Kind.magnet => const Color(0xFFE91E63),
      };
      if (e.kind == _Kind.fare) {
        canvas.drawCircle(Offset(e.x, y), w * 0.35, paint);
      } else if (e.kind == _Kind.pothole) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(e.x, y + h * 0.4), width: w, height: h * 0.4),
          paint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          paint,
        );
      }
    }
    // Rickshaw — selected Garage paint picture, or flat shape.
    final rx = size.x * 0.18;
    final ry = laneY(game.lane, size) - game.jumpOffset;
    final rickshawPicture = game.pictures[controller.rickshaw.spriteKey];
    if (rickshawPicture != null) {
      _drawPicture(
        canvas,
        rickshawPicture,
        rx,
        ry,
        size.x * 0.17,
        squashY: game.isSliding ? 0.6 : 1.0,
      );
    } else {
      final rh = game.isSliding ? size.y * 0.04 : size.y * 0.075;
      paint.color = const Color(0xFFFFD600);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rx, ry),
            width: size.x * 0.11,
            height: rh,
          ),
          const Radius.circular(8),
        ),
        paint,
      );
      paint.color = Colors.black;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(rx, ry),
          width: size.x * 0.11,
          height: 4,
        ),
        paint,
      );
    }
    // Sparks.
    paint.color = Colors.amber;
    for (final s in _sparks) {
      canvas.drawCircle(s, 3, paint);
    }
  }
}
