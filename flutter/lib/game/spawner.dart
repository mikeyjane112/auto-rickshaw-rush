import 'dart:math' as math;

/// Spawn plan for one wave — pure Dart, testable.
/// Port of Godot `scripts/spawner.gd`: difficulty is
/// distance-driven, spawn interval shrinks 1.4s → 0.7s, and the
/// fairness rule is enforced here: never block all three lanes
/// at the same distance. At least one lane is always passable.
/// The first 30 seconds are deliberately kind.
class SpawnWave {
  const SpawnWave({
    required this.blockedLanes,
    required this.freeLane,
    required this.hasFare,
    required this.hasPothole,
    required this.hasBanner,
  });

  /// Lanes with a vehicle / barricade (0 = left, 1 = middle, 2 = right).
  final List<int> blockedLanes;

  /// The guaranteed-free lane — where a fare usually goes.
  final int freeLane;
  final bool hasFare;
  final bool hasPothole;
  final bool hasBanner;
}

class Spawner {
  Spawner({math.Random? rng}) : _rng = rng ?? math.Random();

  final math.Random _rng;
  double _timer = 0;

  /// Interval shrinks with distance: 1.4s early, 0.7s late.
  static double intervalFor(double distance, double density) {
    final t = (distance / 2000).clamp(0.0, 1.0);
    return (1.4 + (0.7 - 1.4) * t) / density;
  }

  /// Returns a wave when one is due, else null. Call every frame.
  SpawnWave? update(double dt, double distance, double density) {
    _timer -= dt;
    if (_timer > 0) return null;
    _timer = intervalFor(distance, density);
    return _spawnWave(distance);
  }

  SpawnWave _spawnWave(double distance) {
    final lanes = [0, 1, 2]..shuffle(_rng);
    final blockedCount =
        distance < 500 ? 1 : 1 + _rng.nextInt(2); // 1, or 1–2 later
    final blocked = lanes.sublist(0, blockedCount);
    final freeLane = lanes.firstWhere((l) => !blocked.contains(l));
    return SpawnWave(
      blockedLanes: blocked,
      freeLane: freeLane,
      hasFare: _rng.nextDouble() < 0.8,
      hasPothole: distance > 300 && _rng.nextDouble() < 0.35,
      hasBanner: distance > 600 && _rng.nextDouble() < 0.3,
    );
  }

  void reset() => _timer = 0;
}
