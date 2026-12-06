import 'package:auto_rickshaw_rush/game/runner_state.dart';
import 'package:auto_rickshaw_rush/game/spawner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('speed ramps 12 -> 32 and never exceeds max', () {
    final state = RunnerState()..startRun();
    for (var i = 0; i < 10000; i++) {
      state.tick(0.016);
    }
    expect(state.speed, closeTo(RunnerState.maxSpeed, 0.01));
    expect(state.distance, greaterThan(0));
  });

  test('near-miss combo chains and caps at x8', () {
    final state = RunnerState()..startRun();
    for (var i = 0; i < 20; i++) {
      state.registerNearMiss();
    }
    expect(state.combo, RunnerState.maxCombo);
    expect(state.bestCombo, RunnerState.maxCombo);
  });

  test('crash banks fares and stops the run', () {
    final state = RunnerState()..startRun();
    state.registerFare();
    state.registerFare();
    state.registerCrash();
    expect(state.isRunning, isFalse);
    expect(state.bankedFares, 2);
    expect(state.combo, 0);
  });

  test('spawner never blocks all three lanes', () {
    final spawner = Spawner();
    for (var d = 0.0; d < 5000; d += 100) {
      // Drive the spawner by calling update with large dt.
      final wave = spawner.update(2.0, d, 1.0);
      if (wave != null) {
        expect(wave.blockedLanes.length, lessThan(3));
        expect(wave.blockedLanes.contains(wave.freeLane), isFalse);
      }
    }
  });

  test('spawn interval shrinks with distance', () {
    expect(
      Spawner.intervalFor(0, 1.0),
      greaterThan(Spawner.intervalFor(2000, 1.0)),
    );
  });
}
