import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_font_weights.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Friendly empty / error state.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.sp(32)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: context.sp(72),
              height: context.sp(72),
              decoration: BoxDecoration(
                color: c.surfaceElevated,
                shape: BoxShape.circle,
                border: Border.all(color: c.outline),
              ),
              child: Icon(icon, size: context.sp(30), color: c.textMuted),
            ),
            SizedBox(height: context.h(18)),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(16),
                fontWeight: AppFontWeights.semiBold,
                color: c.textPrimary,
              ),
            ),
            SizedBox(height: context.h(8)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(13),
                fontWeight: AppFontWeights.medium,
                height: 1.5,
                color: c.textSecondary,
              ),
            ),
            if (action != null) ...[
              SizedBox(height: context.h(20)),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
