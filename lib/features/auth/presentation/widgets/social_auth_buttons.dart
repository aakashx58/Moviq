import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';

/// UI-only Google / Apple sign-in buttons for login and onboarding screens.
///
/// Wire [onGooglePressed] and [onApplePressed] to real auth providers later.
class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({
    super.key,
    this.onGooglePressed,
    this.onApplePressed,
    this.dividerLabel = 'or continue with',
  });

  final VoidCallback? onGooglePressed;
  final VoidCallback? onApplePressed;
  final String dividerLabel;

  void _defaultPressed(BuildContext context, String provider) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$provider sign-in is coming soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final buttonBackground = isDark ? c.surface : AppColors.commonWhite;
    final buttonForeground = isDark ? c.textPrimary : AppColors.surface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: c.outline, thickness: 1)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(12)),
              child: Text(
                dividerLabel,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(12),
                  fontWeight: AppFontWeights.medium,
                  color: c.textMuted,
                ),
              ),
            ),
            Expanded(child: Divider(color: c.outline, thickness: 1)),
          ],
        ),
        SizedBox(height: context.h(16)),
        _SocialButton(
          label: 'Continue with Google',
          foreground: buttonForeground,
          background: buttonBackground,
          outline: c.outline,
          icon: Image.asset(
            AppConstants.googleAsset,
            width: context.w(24),
            height: context.h(24),
          ),
          onPressed:
              onGooglePressed ?? () => _defaultPressed(context, 'Google'),
        ),
        SizedBox(height: context.h(12)),
        _SocialButton(
          label: 'Continue with Apple',
          foreground: buttonForeground,
          background: buttonBackground,
          outline: c.outline,
          icon: Image.asset(
            AppConstants.appleAsset,
            width: context.w(24),
            height: context.h(24),
          ),
          onPressed:
              onApplePressed ?? () => _defaultPressed(context, 'Apple'),
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.foreground,
    required this.background,
    required this.outline,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color outline;
  final Widget icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.h(54),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: context.w(22)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: outline),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: context.w(24),
                  height: context.h(24),
                  child: icon,
                ),
                SizedBox(width: context.w(14)),
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(14.5),
                      fontWeight: AppFontWeights.semiBold,
                      letterSpacing: -0.1,
                      color: foreground,
                    ),
                  ),
                ),
                SizedBox(width: context.w(38)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
