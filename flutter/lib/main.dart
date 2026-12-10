import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game/run_controller.dart';
import 'screens/home_screen.dart';

/// Auto Rickshaw Rush — Flutter + Flame, 2D side-view.
///
/// Entry point. Portrait-first with landscape allowed (the game
/// screen reflows; the Flame game resizes to the new aspect).
/// Game loop created per GameScreen so it only runs while playing.
/// The 3D Godot version lives in the parent folder; this is the
/// 2D Flutter port (Flutter + Flame is 2D-only — a proper 3D
/// runner stays in Godot).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait-first, but landscape is allowed: the game screen
  // reflows (road left, controls in a side column) and the
  // Flame game resizes to the new aspect automatically.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(AutoRickshawApp(controller: RunController()));
}

class AutoRickshawApp extends StatelessWidget {
  const AutoRickshawApp({super.key, required this.controller});

  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auto Rickshaw Rush',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: HomeScreen(controller: controller),
    );
  }
}
