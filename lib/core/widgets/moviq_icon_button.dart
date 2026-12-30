import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/responsive.dart';

/// Rounded-square icon button with an optional notification dot.
class MoviqIconButton extends StatelessWidget {
  const MoviqIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badge = false,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final radius = BorderRadius.circular(size * 0.34);

    return Semantics(
      button: true,
      label: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: c.surfaceElevated,
            borderRadius: radius,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Container(
                width: context.w(size),
                height: context.h(size),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: c.outline),
                ),
                child: Icon(icon, size: context.sp(size * 0.46), color: c.textPrimary),
              ),
            ),
          ),
          if (badge)
            Positioned(
              top: size * 0.2,
              right: size * 0.22,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.surfaceElevated, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
