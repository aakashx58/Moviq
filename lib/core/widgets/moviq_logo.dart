import 'package:material_ui/material_ui.dart';

import '../constants/app_assets.dart';
import '../constants/app_constants.dart';
import '../constants/app_font_weights.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The Moviq brand mark — `assets/images/logo.png` framed with brand radius.
class MoviqLogo extends StatelessWidget {
  const MoviqLogo({super.key, this.size = 44, this.radius, this.showGlow = false});

  final double size;

  /// Corner radius of the mark. Defaults to 26% of [size], matching the
  /// squircle-like tile in the logo artwork.
  final double? radius;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius ?? size * 0.26);
    final image = ClipRRect(
      borderRadius: borderRadius,
      child: Image.asset(
        AppAssets.logo,
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: '${AppConstants.appName} logo',
      ),
    );

    if (!showGlow) return image;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.34),
            blurRadius: size * 0.34,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: image,
    );
  }
}

/// Logo mark + "Moviq" wordmark.
class MoviqWordmark extends StatelessWidget {
  const MoviqWordmark({super.key, this.logoSize = 30, this.fontSize = 19});

  final double logoSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MoviqLogo(size: logoSize),
        SizedBox(width: fontSize * 0.42),
        Text(
          AppConstants.appName,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: fontSize,
            fontWeight: AppFontWeights.bold,
            letterSpacing: -0.7,
            height: 1,
            color: c.textPrimary,
          ),
        ),
      ],
    );
  }
}
