import 'package:material_ui/material_ui.dart';

/// Moviq brand palette.
///
/// Brand colors are sampled from `assets/images/logo.png` (orange box with
/// amber highlights and deep-orange speed lines on an ink-dark tile).
/// Surface and accent tones come from the clean-minimal dark reference in
/// `docs/design/ui-reference.jpg`.
abstract final class AppColors {
  // Brand — sampled from logo.png.
  static const Color brand = Color(0xFFFD8D1B);
  static const Color brandLight = Color(0xFFFBA52A);
  static const Color brandDeep = Color(0xFFEF6714);
  static const Color ink = Color(0xFF1A0F02);

  // Dark canvas — from the UI reference.
  static const Color background = Color(0xFF0A0A0B);
  static const Color surface = Color(0xFF141416);
  static const Color surfaceElevated = Color(0xFF1C1C1F);
  static const Color surfaceHigh = Color(0xFF27272B);
  static const Color outline = Color(0xFF2E2E33);

  // Text on the dark canvas.
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1A8);
  static const Color textMuted = Color(0xFF6E6E76);

  // Light canvas.
  static const Color lightBackground = Color(0xFFF7F5F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF0EDE9);
  static const Color lightSurfaceHigh = Color(0xFFE7E2DB);
  static const Color lightOutline = Color(0xFFE3DDD5);
  static const Color lightTextPrimary = Color(0xFF141416);
  static const Color lightTextSecondary = Color(0xFF5F5F6B);
  static const Color lightTextMuted = Color(0xFF8F8F9A);

  // Accent pops used across quick actions, cargo icons and statuses.
  static const Color green = Color(0xFF90DF60);
  static const Color teal = Color(0xFF13C682);
  static const Color magenta = Color(0xFFDB12AB);
  static const Color pink = Color(0xFFFF4D8D);
  static const Color blue = Color(0xFF3B82F6);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color amber = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFFF5A5F);
}

/// Semantic color tokens for the current brightness.
@immutable
class MoviqColors extends ThemeExtension<MoviqColors> {
  const MoviqColors({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceHigh,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.brand,
    required this.brandSoft,
    required this.onBrand,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceHigh;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color brand;
  final Color brandSoft;
  final Color onBrand;

  static const MoviqColors dark = MoviqColors(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceElevated: AppColors.surfaceElevated,
    surfaceHigh: AppColors.surfaceHigh,
    outline: AppColors.outline,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    brand: AppColors.brand,
    brandSoft: Color(0xFF3B2410),
    onBrand: AppColors.ink,
  );

  static const MoviqColors light = MoviqColors(
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceElevated: AppColors.lightSurfaceElevated,
    surfaceHigh: AppColors.lightSurfaceHigh,
    outline: AppColors.lightOutline,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    brand: AppColors.brandDeep,
    brandSoft: Color(0xFFFFE8D1),
    onBrand: Colors.white,
  );

  @override
  MoviqColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceHigh,
    Color? outline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? brand,
    Color? brandSoft,
    Color? onBrand,
  }) {
    return MoviqColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      outline: outline ?? this.outline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      brand: brand ?? this.brand,
      brandSoft: brandSoft ?? this.brandSoft,
      onBrand: onBrand ?? this.onBrand,
    );
  }

  @override
  MoviqColors lerp(ThemeExtension<MoviqColors>? other, double t) {
    if (other is! MoviqColors) return this;
    return MoviqColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      brandSoft: Color.lerp(brandSoft, other.brandSoft, t)!,
      onBrand: Color.lerp(onBrand, other.onBrand, t)!,
    );
  }
}

extension MoviqThemeX on BuildContext {
  /// Semantic Moviq color tokens for the active theme.
  MoviqColors get moviq =>
      Theme.of(this).extension<MoviqColors>() ?? MoviqColors.dark;
}
