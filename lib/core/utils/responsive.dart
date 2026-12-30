import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

/// Reference design size (width × height in logical pixels).
/// Moviq UI reference is built for a 375 × 812 canvas.
class Responsive {
  static const double designWidth = 375;
  static const double designHeight = 812;
}

/// Convenience extensions for responsive sizing.
/// Usage:
///   context.sp(14)   — scaled font size
///   context.w(20)    — scaled width
///   context.h(26)    — scaled height
extension ResponsiveContext on BuildContext {
  double sp(double size) => size.sp;
  double w(double size) => size.w;
  double h(double size) => size.h;
}
