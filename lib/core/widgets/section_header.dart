import 'package:material_ui/material_ui.dart';

import '../constants/app_font_weights.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

/// Section title with an optional trailing text action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: context.sp(14),
            fontWeight: AppFontWeights.semiBold,
            letterSpacing: 1.2,
            color: c.textMuted,
          ),
        ),
        const Spacer(),
        if (actionLabel != null && onAction != null) ...[
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(13),
                fontWeight: AppFontWeights.semiBold,
                color: c.brand,
              ),
            ),
          ),
        ],
        if (trailing != null) ...[SizedBox(width: context.w(8)), trailing!],
      ],
    );
  }
}
