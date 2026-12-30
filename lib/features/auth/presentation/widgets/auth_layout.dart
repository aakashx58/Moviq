import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/moviq_icon_button.dart';
import '../../../../core/widgets/moviq_logo.dart';

/// Shared scaffold for Login and Register — clean, centered, scrollable.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.w(24),
            context.h(8),
            context.w(24),
            context.h(32),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      MoviqIconButton(
                        icon: AppIcons.arrowBack,
                        tooltip: 'Back',
                        size: context.w(42),
                        onTap: () {
                          if (context.canPop()) context.pop();
                        },
                      ),
                      const Spacer(),
                      const MoviqWordmark(logoSize: 28, fontSize: 17),
                    ],
                  ),
                  SizedBox(height: context.h(36)),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(height: context.h(10)),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(14),
                      fontWeight: AppFontWeights.medium,
                      height: 1.5,
                      color: c.textSecondary,
                    ),
                  ),
                  SizedBox(height: context.h(28)),
                  child,
                  if (footer != null) ...[
                    SizedBox(height: context.h(24)),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Prompt at the bottom of auth screens to switch between login and register.
class AuthSwitchPrompt extends StatelessWidget {
  const AuthSwitchPrompt({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          prompt,
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: context.sp(13),
            fontWeight: AppFontWeights.medium,
            color: c.textMuted,
          ),
        ),
        SizedBox(width: context.w(6)),
        TextButton(
          onPressed: onTap,
          child: Text(
            actionLabel,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(13),
              fontWeight: AppFontWeights.semiBold,
              color: c.brand,
            ),
          ),
        ),
      ],
    );
  }
}

/// Error banner shown below the header on auth screens.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(14),
        vertical: context.h(12),
      ),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(context.sp(12)),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.errorOutline,
            size: context.sp(18),
            color: AppColors.danger,
          ),
          SizedBox(width: context.w(10)),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(12.5),
                fontWeight: AppFontWeights.medium,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
