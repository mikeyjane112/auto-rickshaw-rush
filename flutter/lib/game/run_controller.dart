import 'package:flutter/foundation.dart';
import '../models/rickshaw.dart';
import '../models/route.dart';
import 'runner_state.dart';

/// Owns a run + the between-run meta (Garage, routes, best).
///
/// Performance: the HUD listens to this one [ChangeNotifier];
/// the Flame loop never calls setState. HUD rebuilds happen on
/// crash / fare / combo change — a few times a second at most,
/// not 60×/second. Best distance is kept in memory in v1
/// (SharedPreferences wiring is the next step, dependency is
/// already in pubspec).
class RunController extends ChangeNotifier {
  final RunnerState state = RunnerState();

  RouteInfo route = routes.first;
  RickshawInfo rickshaw = rickshaws.first;
  String driverId = 'raju';

  /// Time of day for the run ('day' / 'sunset' / 'night').
  /// Cosmetic only — same roads, same traffic, same scoring.
  /// Defaults to the selected route's canonical time.
  String timeOfDay = routes.first.defaultTimeOfDay;

  void selectTimeOfDay(String t) {
    if (t != 'day' && t != 'sunset' && t != 'night') return;
    timeOfDay = t;
    notifyListeners();
  }

  void selectDriver(String id) {
    if (!drivers.any((d) => d.id == id)) return;
    driverId = id;
    notifyListeners();
  }

  final Set<String> ownedGarage = {};
  bool shieldActive = false;
  bool magnetActive = false;
  bool turboActive = false;
  double turboTimeLeft = 0;

  int get bankedFares => state.bankedFares;

  /// Buy a Garage item with banked fares. Returns false if the
  /// player cannot afford it or already owns it.
  bool buyGarage(GarageItem item) {
    if (ownedGarage.contains(item.id)) return false;
    if (state.bankedFares < item.priceFares) return false;
    state.bankedFares -= item.priceFares;
    ownedGarage.add(item.id);
    notifyListeners();
    return true;
  }

  void selectRoute(RouteInfo r) {
    if (state.bankedFares < r.unlockFares && r.unlockFares > 0) return;
    route = r;
    // A new route resets the light to its canonical time, so
    // the background always matches the route's own art.
    timeOfDay = r.defaultTimeOfDay;
    notifyListeners();
  }

  void selectRickshaw(RickshawInfo r) {
    if (state.bankedFares < r.unlockFares && r.unlockFares > 0) return;
    rickshaw = r;
    state.topSpeedBonus = r.topSpeedBonus;
    notifyListeners();
  }

  void startRun() {
    shieldActive = ownedGarage.contains('shield_chassis');
    magnetActive = ownedGarage.contains('fare_magnet');
    turboActive = false;
    turboTimeLeft = 0;
    state.startRun();
    notifyListeners();
  }

  void endRun() {
    state.registerCrash();
    notifyListeners();
  }

  void onNearMiss() {
    state.registerNearMiss();
    notifyListeners();
  }

  void onFare() {
    state.registerFare();
    notifyListeners();
  }
}
