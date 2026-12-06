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
  static Size gameArea(BoxConstraints c) {
    final width = c.maxWidth;
    final height = math.min(c.maxHeight * 0.62, 620.0);
    return Size(width, height);
  }

  /// Minimum touch target (Material: 48px). Lane / jump / slide
  /// buttons never go below this, even on a 360px phone.
  static const double minTouch = 48.0;

  static double bodyText(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return (14 + (w - 360) / 120).clamp(14.0, 18.0);
  }
}
