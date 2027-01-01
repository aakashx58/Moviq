import 'package:material_ui/material_ui.dart';

import '../constants/app_font_weights.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'brand_button.dart';

enum ConfirmationVariant {
  danger,
  warning,
  info,
}

/// Reusable confirmation dialog with consistent styling.
class ConfirmationDialog extends StatelessWidget {
  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.variant = ConfirmationVariant.danger,
    this.icon,
    this.iconColor,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final ConfirmationVariant variant;
  final IconData? icon;
  final Color? iconColor;

  /// Shows the dialog and returns true if confirmed.
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
    ConfirmationVariant variant = ConfirmationVariant.danger,
    IconData? icon,
    Color? iconColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        variant: variant,
        icon: icon,
        iconColor: iconColor,
      ),
    );
  }

  Color _getConfirmColor(BuildContext context, MoviqColors c) {
    switch (variant) {
      case ConfirmationVariant.danger:
        return AppColors.danger;
      case ConfirmationVariant.warning:
        return AppColors.amber;
      case ConfirmationVariant.info:
        return c.brand;
    }
  }

  BrandButtonVariant _getConfirmVariant() {
    switch (variant) {
      case ConfirmationVariant.danger:
        return BrandButtonVariant.danger;
      case ConfirmationVariant.warning:
        return BrandButtonVariant.danger;
      case ConfirmationVariant.info:
        return BrandButtonVariant.primary;
    }
  }

  Color _getIconColor(BuildContext context, MoviqColors c) {
    return iconColor ?? _getConfirmColor(context, c);
  }

  IconData _getDefaultIcon() {
    switch (variant) {
      case ConfirmationVariant.danger:
        return Icons.delete_rounded;
      case ConfirmationVariant.warning:
        return Icons.warning_amber_rounded;
      case ConfirmationVariant.info:
        return Icons.info_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final displayIcon = icon ?? _getDefaultIcon();
    final displayIconColor = iconColor ?? _getConfirmColor(context, c);

    return AlertDialog(
      backgroundColor: c.surfaceElevated,
      surfaceTintColor: AppColors.commonTransparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.sp(24)),
      ),
      titlePadding: EdgeInsets.fromLTRB(
        context.w(22),
        context.h(22),
        context.w(22),
        0,
      ),
      contentPadding: EdgeInsets.fromLTRB(
        context.w(22),
        context.h(10),
        context.w(22),
        context.h(20),
      ),
      title: Row(
        children: [
          Container(
            width: context.w(36),
            height: context.h(36),
            decoration: BoxDecoration(
              color: displayIconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(context.sp(12)),
            ),
            child: Icon(
              displayIcon,
              size: context.sp(18),
              color: displayIconColor,
            ),
          ),
          SizedBox(width: context.w(12)),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(18),
                fontWeight: AppFontWeights.bold,
                letterSpacing: -0.3,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: context.sp(13.5),
          fontWeight: AppFontWeights.medium,
          height: 1.5,
          color: c.textSecondary,
        ),
      ),
      actionsPadding: EdgeInsets.fromLTRB(
        context.w(12),
        0,
        context.w(12),
        context.h(12),
      ),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        Flexible(
          child: BrandButton(
            label: cancelLabel,
            variant: BrandButtonVariant.surface,
            height: context.h(36),
            expanded: false,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ),
        SizedBox(width: context.w(8)),
        Flexible(
          child: BrandButton(
            label: confirmLabel,
            variant: _getConfirmVariant(),
            height: context.h(36),
            expanded: false,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
  }
}
