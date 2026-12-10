import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../game/run_controller.dart';
import '../models/rickshaw.dart';
import '../models/route.dart';
import '../utils/responsive.dart';
import 'game_screen.dart';

/// Home: play, route picker, Garage, rickshaw picker.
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
                  const _SectionTitle('Garage — spend banked fares'),
                  ...garageItems.map(
                    (item) => _GarageRow(item: item, controller: controller),
                  ),
                  const SizedBox(height: 16),
                  const _SectionTitle('Rickshaws'),
                  ...rickshaws.map(
                    (r) => ListTile(
                      leading: SvgPicture.asset(
                        r.spriteAsset,
                        width: 56,
                        height: 40,
                        fit: BoxFit.contain,
                      ),
                      title: Text(r.name,
                          style: const TextStyle(color: Colors.white)),
                      subtitle: Text(
                        r.unlockFares == 0
                            ? 'Top speed +${r.topSpeedBonus}'
                            : 'Unlock: ${r.unlockFares} fares',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      onTap: () => controller.selectRickshaw(r),
                    ),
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
