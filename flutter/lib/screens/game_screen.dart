import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import '../game/run_controller.dart';
import '../game/runner_game.dart';
import '../utils/responsive.dart';

/// Play screen: HUD (Flutter) + Flame road + controls.
///
/// Controls: swipe left/right = lane, swipe up / tap = jump,
/// swipe down = slide. On-screen buttons do the same (min 48px),
/// so the game is playable one-handed and without swipe.
/// The HUD rebuilds only when [RunController] notifies — never
/// per Flame frame.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.controller});

  final RunController controller;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final RunnerGame _game;

  @override
  void initState() {
    super.initState();
    _game = RunnerGame(widget.controller);
    widget.controller.startRun();
  }

  void _onSwipe(DragEndDetails details) {
    final v = details.velocity.pixelsPerSecond;
    if (v.dx.abs() > v.dy.abs()) {
      if (v.dx < 0) {
        _game.moveLeft();
      } else {
        _game.moveRight();
      }
    } else if (v.dy < 0) {
      _game.jump();
    } else if (v.dy > 0) {
      _game.slide();
    }
  }

  String _timeLabel(String t) => switch (t) {
        'day' => 'Day',
        'night' => 'Night',
        _ => 'Sunset',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B2A4A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => Text(
            '${widget.controller.route.name} • ${_timeLabel(widget.controller.timeOfDay)}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Restart run',
            onPressed: () {
              widget.controller.startRun();
              setState(() {});
            },
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Landscape: road on the left, controls in a side
            // column on the right. Portrait: the classic stack.
            if (constraints.maxWidth > constraints.maxHeight) {
              return _landscape();
            }
            final area = Responsive.gameArea(constraints);
            return Column(
              children: [
                _Hud(controller: widget.controller),
                const SizedBox(height: 8),
                GestureDetector(
                  onHorizontalDragEnd: _onSwipe,
                  onVerticalDragEnd: _onSwipe,
                  onTap: () => _game.jump(),
                  child: SizedBox(
                    width: area.width,
                    height: area.height,
                    child: RepaintBoundary(
                      child: GameWidget(game: _game),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _Controls(game: _game),
                const SizedBox(height: 8),
                _RunEnd(controller: widget.controller),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Landscape layout: the Flame game flexes to the space left
  /// after the HUD, so it never overflows a short screen; the
  /// controls live in a 150px side column, each still 56px tall.
  Widget _landscape() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              _Hud(controller: widget.controller),
              const SizedBox(height: 8),
              Expanded(
                child: GestureDetector(
                  onHorizontalDragEnd: _onSwipe,
                  onVerticalDragEnd: _onSwipe,
                  onTap: () => _game.jump(),
                  child: RepaintBoundary(
                    child: GameWidget(game: _game),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 150,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Controls(game: _game, axis: Axis.vertical),
                const SizedBox(height: 8),
                _RunEnd(controller: widget.controller),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({required this.controller});
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.state;
        // Wrap, not Row: on a 360px phone the combo chip would
        // push a 4-chip Row past the edge and overflow.
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              _Chip(label: '🛺 ${s.distance.toInt()} m'),
              _Chip(label: '🪙 ${s.fares} fares'),
              if (s.combo > 1)
                _Chip(label: '🔥 ×${s.combo} combo'),
              _Chip(label: '${s.speed.toInt()} km/h'),
            ],
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        // 320px phones get 12px chip text so four chips fit.
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: Responsive.isTiny(context) ? 12 : 14,
          ),
        ),
      );
}

class _Controls extends StatelessWidget {
  const _Controls({required this.game, this.axis = Axis.horizontal});
  final RunnerGame game;

  /// Horizontal: buttons share the width in a row (portrait).
  /// Vertical: buttons stack full-width (landscape side column).
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final buttons = [
      _ControlButton(label: '◀', onPressed: game.moveLeft),
      _ControlButton(label: '▲ Jump', onPressed: game.jump),
      _ControlButton(label: '▼ Slide', onPressed: game.slide),
      _ControlButton(label: '▶', onPressed: game.moveRight),
    ];
    if (axis == Axis.vertical) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            buttons[i],
          ],
        ],
      );
    }
    // Expanded buttons share the width evenly: on a 360px phone
    // each is ~78px wide and 56px tall, labels scale down
    // instead of overflowing.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          for (var i = 0; i < buttons.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: buttons[i]),
          ],
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, Responsive.minTouch),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label),
          ),
        ),
      );
}

class _RunEnd extends StatelessWidget {
  const _RunEnd({required this.controller});
  final RunController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.state;
        if (s.isRunning) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Crash! Score ${s.score()}  •  Best ${s.bestDistance.toInt()} m',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => controller.startRun(),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(160, Responsive.minTouch),
                ),
                child: const Text('🔁 Run again'),
              ),
            ],
          ),
        );
      },
    );
  }
}
