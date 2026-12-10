/// City routes — port of `data/routes.json` (v1 scope lock:
/// one city, Mumbai Marine Drive; others unlock with fares).
/// A route is a skin + spawn profile, not a new game.
class RouteInfo {
  const RouteInfo({
    required this.id,
    required this.name,
    required this.trafficDensity,
    required this.unlockFares,
  });

  final String id;
  final String name;
  final double trafficDensity;
  final int unlockFares;

  /// Sky / road colours per route (fallback while the
  /// background sprite loads, or if it fails to load).
  (int sky, int road) get palette => switch (id) {
        'old_delhi' => (0xFFFFE0B2, 0xFF5D4037),
        'chennai_beach' => (0xFFB3E5FC, 0xFF4E342E),
        'jaipur_pink' => (0xFFF8BBD0, 0xFF6D4C41),
        _ => (0xFFFFCC80, 0xFF3E2723), // Marine Drive sunset
      };

  /// The time of day the base background art shows.
  /// Marine Drive is a sunset; the others are day.
  String get defaultTimeOfDay => switch (id) {
        'marine_drive' => 'sunset',
        _ => 'day',
      };

  /// Regenerated background art for this route
  /// (assets/sprites/bg-<route>.svg, see ../../assets/README.md).
  String get backgroundAsset => backgroundAssetFor(defaultTimeOfDay);

  /// Background for a chosen time of day ('day' / 'sunset' /
  /// 'night'). The canonical time uses the base file; the other
  /// two use the variant sibling (same composition, different
  /// light) — 12 backgrounds across the 4 routes.
  String backgroundAssetFor(String timeOfDay) {
    if (timeOfDay == defaultTimeOfDay) return backgroundAsset;
    return 'sprites/bg-$id-$timeOfDay.svg';
  }
}

const routes = <RouteInfo>[
  RouteInfo(
    id: 'marine_drive',
    name: 'Marine Drive, Mumbai',
    trafficDensity: 1.0,
    unlockFares: 0,
  ),
  RouteInfo(
    id: 'old_delhi',
    name: 'Old Delhi lanes',
    trafficDensity: 1.2,
    unlockFares: 500,
  ),
  RouteInfo(
    id: 'chennai_beach',
    name: 'Chennai beach road',
    trafficDensity: 1.1,
    unlockFares: 1200,
  ),
  RouteInfo(
    id: 'jaipur_pink',
    name: 'Jaipur Pink City',
    trafficDensity: 1.3,
    unlockFares: 2500,
  ),
];
