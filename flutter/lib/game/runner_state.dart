import 'dart:math' as math;

/// Run state: speed, distance, fares, combo, best score.
/// Pure Dart — no Flutter, no Flame — unit-testable.
/// Port of Godot `scripts/game_state.gd`: same constants,
/// same ramp, same scoring. No ads, no IAP, no save in v1.
class RunnerState {
  static const baseSpeed = 12.0;
  static const maxSpeed = 32.0;
  static const speedRampPerMetre = 0.004;
  static const maxCombo = 8;

  bool isRunning = false;
  double distance = 0;
  double speed = baseSpeed;
  int fares = 0;
  int bankedFares = 0;
  int combo = 0;
  int bestCombo = 0;
  double bestDistance = 0;

  /// Extra top speed from the chosen rickshaw (0 / 1 / 2).
  double topSpeedBonus = 0;

  double get maxSpeedNow => maxSpeed + topSpeedBonus;

  void startRun() {
    isRunning = true;
    distance = 0;
    speed = baseSpeed;
    fares = 0;
    combo = 0;
    bestCombo = 0;
  }

  void tick(double dt) {
    if (!isRunning) return;
    distance += speed * dt;
    speed = math.min(
      maxSpeedNow,
      baseSpeed + distance * speedRampPerMetre,
    );
  }

  /// A near-miss chains the combo: x2, x3 … capped at x8.
  /// The combo is the clip moment — a near-miss is made for Reels.
  void registerNearMiss() {
    combo = math.min(combo + 1, maxCombo);
    bestCombo = math.max(bestCombo, combo);
    fares += combo;
  }

  void registerFare() => fares += 1;

  void registerCrash() {
    isRunning = false;
    combo = 0;
    bankedFares += fares;
    bestDistance = math.max(bestDistance, distance);
  }

  int score() => distance.toInt() + fares * 10 + bestCombo * 50;
}
