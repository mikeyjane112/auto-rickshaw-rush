/// Rickshaws + drivers — port of `data/rickshaws.json`.
/// Upgrades are the between-run meta. Stat differences are
/// small and fair; no pay-to-win. v1: 3 rickshaws only.
class RickshawInfo {
  const RickshawInfo({
    required this.id,
    required this.name,
    required this.topSpeedBonus,
    required this.unlockFares,
  });

  final String id;
  final String name;
  final double topSpeedBonus;
  final int unlockFares;

  /// Regenerated paint sprite for this rickshaw
  /// (assets/sprites/rickshaw-<id>.svg).
  String get spriteAsset => 'sprites/rickshaw-$id.svg';

  /// Key into [RunnerGame.pictures] (file name without extension).
  String get spriteKey => spriteAsset.split('/').last.replaceAll('.svg', '');
}

const rickshaws = <RickshawInfo>[
  RickshawInfo(
    id: 'yellow_black',
    name: 'Yellow-Black Classic',
    topSpeedBonus: 0,
    unlockFares: 0,
  ),
  RickshawInfo(
    id: 'green_cream',
    name: 'Green-Cream Deluxe',
    topSpeedBonus: 1,
    unlockFares: 800,
  ),
  RickshawInfo(
    id: 'festival',
    name: 'Festival Special',
    topSpeedBonus: 2,
    unlockFares: 2000,
  ),
];

class DriverInfo {
  const DriverInfo({
    required this.id,
    required this.name,
    required this.bonus,
  });

  final String id;
  final String name;
  final String bonus;
}

const drivers = <DriverInfo>[
  DriverInfo(id: 'raju', name: 'Raju', bonus: 'fares +10%'),
  DriverInfo(id: 'meera', name: 'Meera', bonus: 'near-miss window +20%'),
  DriverInfo(id: 'salim', name: 'Salim', bonus: 'combo lasts 2s longer'),
];

/// Garage items — the twist meta from the web prototype:
/// fares banked between runs buy these. Prices in fares (₹).
class GarageItem {
  const GarageItem({
    required this.id,
    required this.name,
    required this.priceFares,
    required this.description,
  });

  final String id;
  final String name;
  final int priceFares;
  final String description;
}

const garageItems = <GarageItem>[
  GarageItem(
    id: 'shield_chassis',
    name: 'Shield Chassis',
    priceFares: 80,
    description: 'Survive one crash per run',
  ),
  GarageItem(
    id: 'fare_magnet',
    name: 'Fare Magnet',
    priceFares: 120,
    description: 'Fares drift towards you',
  ),
  GarageItem(
    id: 'turbo_meter',
    name: 'Turbo Meter',
    priceFares: 200,
    description: 'Turbo boost, double fares for 10s',
  ),
];
