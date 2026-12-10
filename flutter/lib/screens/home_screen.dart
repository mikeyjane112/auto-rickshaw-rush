import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../game/run_controller.dart';
import '../models/rickshaw.dart';
import '../models/route.dart';
import '../utils/responsive.dart';
import 'game_screen.dart';

/// Home: play, route + time-of-day picker, Garage, rickshaw
/// and driver pickers, banked-fares / best-distance stats.
/// All const widgets where possible; nothing animates per frame.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2A4A),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Regenerated rickshaw art as the header.
                  SvgPicture.asset(
                    'assets/sprites/rickshaw-yellow-black.svg',
                    height: 110,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '🛺 Auto Rickshaw Rush',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: Responsive.titleFont(constraints.maxWidth),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Dodge traffic. Chain near-misses. Bank fares.',
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Banked fares + best distance — the Garage
                  // economy and the score to beat, always visible.
                  _StatsRow(controller: controller),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              GameScreen(controller: controller),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8F00),
                        foregroundColor: Colors.white,
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                      child: const Text('▶  Start engine'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionTitle('Routes'),
                  ...routes.map((r) => _RouteRow(route: r, controller: controller)),
                  const SizedBox(height: 16),
                  const _SectionTitle('Time of day'),
                  _TimePicker(controller: controller),
                  const SizedBox(height: 16),
                  const _SectionTitle('Garage — spend banked fares'),
                  ...garageItems.map(
                    (item) => _GarageRow(item: item, controller: controller),
                  ),
                  const SizedBox(height: 16),
                  const _SectionTitle('Rickshaws'),
                  ...rickshaws.map(
                    (r) => _RickshawRow(rickshaw: r, controller: controller),
                  ),
                  const SizedBox(height: 16),
                  const _SectionTitle('Drivers'),
                  ...drivers.map(
                    (d) => _DriverRow(driver: d, controller: controller),
                  ),
                  if (wide) const SizedBox(height: 8),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.controller});
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.state;
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _StatChip(label: '🪙 ${controller.bankedFares} banked'),
            _StatChip(label: '🏆 Best ${s.bestDistance.toInt()} m'),
            _StatChip(label: '🛺 ${controller.rickshaw.name}'),
          ],
        );
      },
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: Responsive.isTiny(context) ? 12 : 14,
          ),
        ),
      );
}

class _TimePicker extends StatelessWidget {
  const _TimePicker({required this.controller});
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    // Day / Sunset / Night — same roads, same traffic, only
    // the light changes (12 backgrounds across 4 routes).
    const times = [
      ('day', '☀️ Day'),
      ('sunset', '🌇 Sunset'),
      ('night', '🌙 Night'),
    ];
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (id, label) in times)
            ChoiceChip(
              label: Text(label),
              selected: controller.timeOfDay == id,
              onSelected: (_) => controller.selectTimeOfDay(id),
              selectedColor: const Color(0xFFFF8F00),
              labelStyle: TextStyle(
                color: controller.timeOfDay == id
                    ? Colors.white
                    : Colors.white70,
              ),
              // Padded tap target: min 48px tall on any phone.
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
        ],
      ),
    );
  }
}

class _RickshawRow extends StatelessWidget {
  const _RickshawRow({required this.rickshaw, required this.controller});
  final RickshawInfo rickshaw;
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListTile(
        leading: SvgPicture.asset(
          rickshaw.spriteAsset,
          width: 56,
          height: 40,
          fit: BoxFit.contain,
        ),
        title: Text(rickshaw.name,
            style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          rickshaw.unlockFares == 0
              ? 'Top speed +${rickshaw.topSpeedBonus}'
              : 'Unlock: ${rickshaw.unlockFares} fares',
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: controller.rickshaw.id == rickshaw.id
            ? const Icon(Icons.check, color: Colors.amber)
            : null,
        onTap: () => controller.selectRickshaw(rickshaw),
      ),
    );
  }
}

class _DriverRow extends StatelessWidget {
  const _DriverRow({required this.driver, required this.controller});
  final DriverInfo driver;
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListTile(
        leading: const Icon(Icons.person, color: Colors.amber),
        title: Text(driver.name,
            style: const TextStyle(color: Colors.white)),
        subtitle: Text(
          driver.bonus,
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: controller.driverId == driver.id
            ? const Icon(Icons.check, color: Colors.amber)
            : null,
        onTap: () => controller.selectDriver(driver.id),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.route, required this.controller});
  final RouteInfo route;
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final locked = route.unlockFares > controller.bankedFares;
        final selected = controller.route.id == route.id;
        return ListTile(
          leading: SvgPicture.asset(
            'assets/sprites/icon-route.svg',
            width: 28,
            height: 28,
          ),
          title: Text(route.name,
              style: const TextStyle(color: Colors.white)),
          subtitle: Text(
            locked
                ? 'Unlock: ${route.unlockFares} fares (you have ${controller.bankedFares})'
                : 'Traffic ×${route.trafficDensity}',
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: selected
              ? const Icon(Icons.check, color: Colors.amber)
              : null,
          onTap: locked ? null : () => controller.selectRoute(route),
        );
      },
    );
  }
}

class _GarageRow extends StatelessWidget {
  const _GarageRow({required this.item, required this.controller});
  final GarageItem item;
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final owned = controller.ownedGarage.contains(item.id);
        final afford = controller.bankedFares >= item.priceFares;
        return ListTile(
          leading: SvgPicture.asset(
            switch (item.id) {
              'shield_chassis' => 'assets/sprites/shield.svg',
              'fare_magnet' => 'assets/sprites/magnet.svg',
              _ => 'assets/sprites/coin.svg',
            },
            width: 28,
            height: 28,
          ),
          title: Text(item.name,
              style: const TextStyle(color: Colors.white)),
          subtitle: Text(
            owned ? 'Owned ✓' : '${item.description} — ${item.priceFares} fares',
            style: const TextStyle(color: Colors.white70),
          ),
          trailing: owned
              ? null
              : ElevatedButton(
                  onPressed: afford
                      ? () {
                          if (!controller.buyGarage(item)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Not enough banked fares'),
                              ),
                            );
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(64, Responsive.minTouch),
                  ),
                  child: const Text('Buy'),
                ),
        );
      },
    );
  }
}
