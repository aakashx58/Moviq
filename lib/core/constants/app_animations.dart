import 'package:material_ui/material_ui.dart';

/// Centralized animation constants for consistent motion across the app.
abstract class AppAnimations {
  // Animation durations
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationSlow = Duration(milliseconds: 300);
  static const Duration durationSlowest = Duration(milliseconds: 500);

  // Common curves
  static const Curve curveFastOut = Curves.easeOutCubic;
  static const Curve curveStandard = Curves.easeInOutCubic;
  static const Curve curveEnter = Curves.easeOutQuart;
  static const Curve curveExit = Curves.easeInQuart;
  static const Curve curveBounce = Curves.elasticOut;
  static const Curve curveSharp = Curves.easeInOut;

  // Page transitions
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);
  static const Curve pageTransitionCurve = Curves.easeInOutCubic;

  // Dialog / bottom sheet
  static const Duration sheetTransitionDuration = Duration(milliseconds: 250);
  static const Curve sheetTransitionCurve = Curves.easeOutCubic;

  // Button press
  static const Duration buttonPressDuration = Duration(milliseconds: 100);
  static const Curve buttonPressCurve = Curves.easeOut;

  // List item animations
  static const Duration listItemStaggerDelay = Duration(milliseconds: 50);
  static const Duration listItemDuration = Duration(milliseconds: 300);
  static const Curve listItemCurve = Curves.easeOutCubic;

  // Loading / progress
  static const Duration loadingSpinnerDuration = Duration(milliseconds: 1000);
  static const Curve loadingSpinnerCurve = Curves.linear;

  // Hero animations
  static const Duration heroTransitionDuration = Duration(milliseconds: 400);
  static const Curve heroTransitionCurve = Curves.easeInOutCubic;

  // Fade animations
  static const Duration fadeFast = Duration(milliseconds: 150);
  static const Duration fadeNormal = Duration(milliseconds: 250);
  static const Duration fadeSlow = Duration(milliseconds: 400);
}
