import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import 'app_font_weights.dart';

/// Centralized typography and animation constants for consistent text styling and motion across the app.
/// All sizes are in logical pixels (sp) and work with `context.sp()`.
abstract class AppTypography {
  // Font family
  static const String fontFamily = 'PlusJakartaSans';

  // Font sizes
  static const double fontSizeXxs = 10;
  static const double fontSizeXs = 11;
  static const double fontSizeSm = 12;
  static const double fontSizeBase = 13;
  static const double fontSizeMd = 14;
  static const double fontSizeLg = 15;
  static const double fontSizeXl = 16;
  static const double fontSize2xl = 18;
  static const double fontSize3xl = 20;
  static const double fontSize4xl = 28;
  static const double fontSize5xl = 32;

  // Line heights
  static const double lineHeightTight = 1.15;
  static const double lineHeightSnug = 1.2;
  static const double lineHeightNormal = 1.4;
  static const double lineHeightRelaxed = 1.45;
  static const double lineHeightLoose = 1.5;

  // Letter spacing
  static const double letterSpacingTightest = -1.2;
  static const double letterSpacingTighter = -0.9;
  static const double letterSpacingTight = -0.4;
  static const double letterSpacingNormal = 0;
  static const double letterSpacingWide = 1.2;

  // Predefined text styles (using responsive sizing via context.sp())
  // These are helpers for common text patterns

  // Headings
  static TextStyle headlineLarge(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSize5xl),
    fontWeight: AppFontWeights.bold,
    height: lineHeightTight,
    letterSpacing: letterSpacingTightest,
    color: c.textPrimary,
  );

  static TextStyle headlineMedium(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSize4xl),
    fontWeight: AppFontWeights.bold,
    height: lineHeightTight,
    letterSpacing: letterSpacingTighter,
    color: c.textPrimary,
  );

  static TextStyle titleLarge(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSize3xl),
    fontWeight: AppFontWeights.bold,
    letterSpacing: letterSpacingTight,
    color: c.textPrimary,
  );

  // Body text
  static TextStyle bodyLarge(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeLg),
    fontWeight: AppFontWeights.semiBold,
    color: c.textPrimary,
  );

  static TextStyle bodyMedium(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeMd),
    fontWeight: AppFontWeights.medium,
    height: lineHeightRelaxed,
    color: c.textSecondary,
  );

  static TextStyle bodySmall(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeSm),
    fontWeight: AppFontWeights.medium,
    height: lineHeightNormal,
    color: c.textMuted,
  );

  // Labels / buttons
  static TextStyle labelLarge(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeMd),
    fontWeight: AppFontWeights.semiBold,
    color: c.textPrimary,
  );

  static TextStyle labelMedium(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeBase),
    fontWeight: AppFontWeights.semiBold,
    color: c.textPrimary,
  );

  static TextStyle labelSmall(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeXs),
    fontWeight: AppFontWeights.semiBold,
    color: c.textPrimary,
  );

  // Captions / hints
  static TextStyle caption(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeXs),
    fontWeight: AppFontWeights.medium,
    color: c.textMuted,
  );

  static TextStyle overline(BuildContext context, MoviqColors c) => TextStyle(
    fontFamily: fontFamily,
    fontSize: context.sp(fontSizeXxs),
    fontWeight: AppFontWeights.semiBold,
    letterSpacing: letterSpacingWide,
    color: c.textMuted,
  );
}
