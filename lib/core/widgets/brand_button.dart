import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

enum BrandButtonVariant {
  /// Moviq orange — primary call to action.
  primary,

  /// High-contrast white pill (dark theme) — matches "Create Account".
  light,

  /// Muted dark pill — matches "Connect Account".
  surface,

  /// Transparent with outline.
  outline,

  /// Destructive tinted action.
  danger,
}

/// Pill-shaped button used across the app.
class BrandButton extends StatelessWidget {
  const BrandButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrandButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expanded = true,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final BrandButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expanded;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    late final Color background;
    late final Color foreground;
    var border = BorderSide.none;

    switch (variant) {
      case BrandButtonVariant.primary:
        background = c.brand;
        foreground = c.onBrand;
      case BrandButtonVariant.light:
        background = isDark ? Colors.white : const Color(0xFF141416);
        foreground = isDark ? const Color(0xFF0A0A0B) : Colors.white;
      case BrandButtonVariant.surface:
        background = isDark ? const Color(0xFF1F1F23) : const Color(0xFF141416);
        foreground = isDark ? const Color(0xFFB9B9BF) : Colors.white;
        border = BorderSide(
          color: isDark ? c.outline : Colors.transparent,
        );
      case BrandButtonVariant.outline:
        background = Colors.transparent;
        foreground = c.textPrimary;
        border = BorderSide(color: c.outline);
      case BrandButtonVariant.danger:
        background = AppColors.danger.withValues(alpha: 0.13);
        foreground = AppColors.danger;
        border = BorderSide(color: AppColors.danger.withValues(alpha: 0.28));
    }

    final effectiveOnPressed = (isLoading || onPressed == null)
        ? null
        : onPressed;

    return SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: ElevatedButton(
        onPressed: effectiveOnPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.55),
          disabledForegroundColor: foreground.withValues(alpha: 0.75),
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: const StadiumBorder(),
          side: border,
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: foreground,
                ),
              )
            else if (icon != null)
              Icon(icon, size: 19, color: foreground),
            if (isLoading || icon != null) const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
                color: foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
