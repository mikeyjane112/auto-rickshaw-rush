import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Responsive helpers — one place for every size decision.
/// Portrait-first, breakpoints on the short side (width in
/// portrait). Pure functions of constraints / MediaQuery — never
/// called from the Flame game loop.
class Responsive {
  const Responsive._();

  static bool isSmall(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 400;

  static bool isLarge(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600;

  /// The game area: full width, capped height so HUD + controls
  /// fit below it on short phones. Returns (width, height).
  /// The second cap reserves ~220px for the HUD, gaps, the
  /// control row and the run-end card, so on a 360×640 phone
  /// the controls stay on screen without scrolling.
  static Size gameArea(BoxConstraints c) {
    final width = c.maxWidth;
    final height = math.min(
      math.min(c.maxHeight * 0.62, 620.0),
      math.max(260.0, c.maxHeight - 220.0),
    );
    return Size(width, height);
  }

  /// Minimum touch target (Material: 48px). Lane / jump / slide
  /// buttons never go below this, even on a 360px phone.
  static const double minTouch = 48.0;

  /// Title size that scales with width: 24px on a 360px phone,
  /// up to 32px on wide screens — never clipped, never tiny.
  static double titleFont(double width) => (width * 0.075).clamp(24.0, 32.0);

  static double bodyText(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return (14 + (w - 360) / 120).clamp(14.0, 18.0);
  }
}
