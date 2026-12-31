import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/moviq_logo.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../shipments/presentation/cubit/shipment_cubit.dart';
import '../../../shipments/presentation/cubit/shipment_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _notificationsEnabled = true;

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> _confirmLogout(BuildContext context, AuthUser user) async {
    final authCubit = context.read<AuthCubit>();
    final router = GoRouter.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final c = dialogContext.moviq;
        return AlertDialog(
          backgroundColor: c.surfaceElevated,
          surfaceTintColor: AppColors.commonTransparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.sp(24))),
          titlePadding: EdgeInsets.fromLTRB(context.w(22), context.h(22), context.w(22), 0),
          contentPadding: EdgeInsets.fromLTRB(
            context.w(22),
            context.h(10),
            context.w(22),
            context.h(20),
          ),
          title: Text(
            user.isGuest ? 'Exit guest session?' : 'Log out of Moviq?',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(18),
              fontWeight: AppFontWeights.bold,
              letterSpacing: -0.3,
              color: c.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                user.isGuest
                    ? 'You can jump back in as a guest any time.'
                    : 'You will need to sign in again to see your shipments on this device.',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(13.5),
                  fontWeight: AppFontWeights.medium,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              SizedBox(height: context.h(22)),
              Row(
                children: [
                  Expanded(
                    child: BrandButton(
                      label: 'Stay',
                      variant: BrandButtonVariant.surface,
                      height: context.h(48),
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  SizedBox(width: context.w(10)),
                  Expanded(
                    child: BrandButton(
                      label: user.isGuest ? 'Exit' : 'Log out',
                      variant: BrandButtonVariant.danger,
                      height: context.h(48),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (confirmed != true) return;

    await authCubit.logout();
    router.go(Routes.onboarding);
  }

  void _showSheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.commonTransparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final c = sheetContext.moviq;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius: BorderRadius.vertical(top: Radius.circular(context.sp(28))),
              border: Border.all(color: c.outline),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  context.w(22),
                  context.h(14),
                  context.w(22),
                  context.h(24),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  void _showPersonalInfo(BuildContext context, AuthUser user) {
    _showSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _SheetHandle()),
          SizedBox(height: context.h(18)),
          const _SheetTitle(title: 'Personal information'),
          SizedBox(height: context.h(14)),
          if (user.isGuest)
            const _SheetBody(
              text: 'You are exploring Moviq as a guest. Sign in to manage your personal details and sync your shipments.',
            )
          else ...[
            _InfoRow(label: 'Name', value: user.name),
            _InfoRow(label: 'Email', value: user.email),
            _InfoRow(label: 'Phone', value: user.phone.isEmpty ? 'Not provided' : user.phone),
            _InfoRow(label: 'Location', value: user.location, isLast: true),
          ],
          SizedBox(height: context.h(18)),
          Builder(
            builder: (sheetContext) => BrandButton(
              label: 'Close',
              variant: BrandButtonVariant.surface,
              height: context.h(50),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ],
      ),
    );
  }

  void _showSupport(BuildContext context) {
    final c = context.moviq;
    _showSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(child: _SheetHandle()),
          SizedBox(height: context.h(18)),
          const _SheetTitle(title: 'Help & support'),
          SizedBox(height: context.h(10)),
          const _SheetBody(
            text:
                'Questions about a shipment, a refund or a rider? Our team replies within minutes.',
          ),
          SizedBox(height: context.h(16)),
          Container(
            padding: EdgeInsets.symmetric(horizontal: context.w(14), vertical: context.h(13)),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(context.sp(16)),
              border: Border.all(color: c.outline),
            ),
            child: Row(
              children: [
                Icon(AppIcons.mail, size: context.sp(18), color: c.brand),
                SizedBox(width: context.w(10)),
                Expanded(
                  child: Text(
                    AppConstants.supportEmail,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(13.5),
                      fontWeight: AppFontWeights.semiBold,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.h(18)),
          Builder(
            builder: (sheetContext) => BrandButton(
              label: 'Close',
              variant: BrandButtonVariant.surface,
              height: context.h(50),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    final c = context.moviq;
    _showSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _SheetHandle(),
          SizedBox(height: context.h(22)),
          const MoviqLogo(size: 76, radius: 22, showGlow: true),
          SizedBox(height: context.h(16)),
          Text(AppConstants.appName, style: Theme.of(context).textTheme.headlineMedium),
          SizedBox(height: context.h(6)),
          Text(
            AppConstants.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(14),
              fontWeight: AppFontWeights.medium,
              color: c.textSecondary,
            ),
          ),
          SizedBox(height: context.h(6)),
          Text(
            'Version ${AppConstants.appVersion}',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(12),
              fontWeight: AppFontWeights.medium,
              color: c.textMuted,
            ),
          ),
          SizedBox(height: context.h(22)),
          Builder(
            builder: (sheetContext) => BrandButton(
              label: 'Close',
              variant: BrandButtonVariant.surface,
              height: context.h(50),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState is AuthAuthenticated ? authState.user : const AuthUser.guest();

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header - matches Orders page style
                Padding(
                  padding: EdgeInsets.fromLTRB(context.w(20), context.h(12), context.w(20), 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
                            SizedBox(height: context.h(6)),
                            Text(
                              'Manage your account and preferences.',
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: context.sp(13),
                                fontWeight: AppFontWeights.medium,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: context.w(12)),
                      Semantics(
                        button: true,
                        label: 'Notifications',
                        child: Material(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(context.sp(14)),
                          child: InkWell(
                            onTap: () => context.push(Routes.notifications),
                            borderRadius: BorderRadius.circular(context.sp(14)),
                            child: Container(
                              width: context.w(44),
                              height: context.h(44),
                              alignment: Alignment.center,
                              child: Icon(
                                AppIcons.notificationsNone,
                                size: context.sp(22),
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.h(16)),

                // Content
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.w(20)),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProfileHeader(user: user),
                          SizedBox(height: context.h(16)),
                          BlocBuilder<ShipmentCubit, ShipmentState>(
                            builder: (context, state) => Row(
                              children: [
                                Expanded(
                                  child: _StatCard(label: 'Total', value: '${state.totalCount}'),
                                ),
                                SizedBox(width: context.w(10)),
                                Expanded(
                                  child: _StatCard(label: 'Active', value: '${state.activeCount}'),
                                ),
                                SizedBox(width: context.w(10)),
                                Expanded(
                                  child: _StatCard(
                                    label: 'Delivered',
                                    value: '${state.deliveredCount}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (user.isGuest) ...[
                            SizedBox(height: context.h(16)),
                            BrandButton(
                              label: 'Sign in to sync your moves',
                              icon: AppIcons.login,
                              onPressed: () => context.go(Routes.login),
                            ),
                          ],
                          SizedBox(height: context.h(24)),
                          const SectionHeader(title: 'Settings'),
                          SizedBox(height: context.h(12)),
                          _SettingsGroup(
                            children: [
                              BlocBuilder<ThemeCubit, ThemeMode>(
                                builder: (context, mode) {
                                  final isDark = mode == ThemeMode.dark;
                                  return _ToggleRow(
                                    icon: AppIcons.darkMode,
                                    title: 'Dark appearance',
                                    subtitle: isDark
                                        ? 'Moviq signature dark theme'
                                        : 'Light theme enabled',
                                    value: isDark,
                                    onChanged: (_) => context.read<ThemeCubit>().toggle(),
                                  );
                                },
                              ),
                              _ToggleRow(
                                icon: AppIcons.notificationsActive,
                                title: 'Notifications',
                                subtitle: 'Shipment updates and rider messages',
                                value: _notificationsEnabled,
                                onChanged: (value) => setState(() => _notificationsEnabled = value),
                              ),
                              _ActionRow(
                                icon: AppIcons.person,
                                title: 'Personal information',
                                onTap: () => _showPersonalInfo(context, user),
                              ),
                              _ActionRow(
                                icon: AppIcons.supportAgent,
                                title: 'Help & support',
                                onTap: () => _showSupport(context),
                              ),
                              _ActionRow(
                                icon: AppIcons.infoOutline,
                                title: 'About Moviq',
                                isLast: true,
                                onTap: () => _showAbout(context),
                              ),
                            ],
                          ),
                          SizedBox(height: context.h(20)),
                          BrandButton(
                            label: user.isGuest ? 'Exit guest session' : 'Log out',
                            variant: BrandButtonVariant.danger,
                            icon: AppIcons.logout,
                            onPressed: () => _confirmLogout(context, user),
                          ),
                          SizedBox(height: context.h(16)),
                          Center(
                            child: Text(
                              'Moviq v${AppConstants.appVersion} · ${AppConstants.tagline}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: AppTheme.fontFamily,
                                fontSize: context.sp(11.5),
                                fontWeight: AppFontWeights.medium,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                          SizedBox(height: context.h(32)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: EdgeInsets.all(context.sp(18)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(context.sp(26)),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          Container(
            width: context.w(64),
            height: context.h(64),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.brandSoft,
              shape: BoxShape.circle,
              border: Border.all(color: c.brand.withValues(alpha: 0.4), width: 1.5),
            ),
            child: Text(
              user.initials,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(22),
                fontWeight: AppFontWeights.bold,
                color: c.brand,
              ),
            ),
          ),
          SizedBox(width: context.w(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.isGuest ? 'Guest user' : user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(19),
                        fontWeight: AppFontWeights.bold,
                        letterSpacing: -0.4,
                        color: c.textPrimary,
                      ),
                    ),
                    if (!user.isGuest) ...[
                      SizedBox(width: context.w(6)),
                      Icon(
                        Icons.verified_rounded,
                        size: context.sp(16),
                        color: AppColors.green,
                      ),
                    ],
                  ],
                ),
                SizedBox(height: context.h(4)),
                Text(
                  user.isGuest ? 'Explore Moviq without an account' : user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(12.5),
                    fontWeight: AppFontWeights.medium,
                    color: c.textSecondary,
                  ),
                ),
                if (user.phone.isNotEmpty && !user.isGuest) ...[
                  SizedBox(height: context.h(2)),
                  Text(
                    user.phone,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(12),
                      fontWeight: AppFontWeights.medium,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: context.w(8)),
          if (user.isGuest)
            const StatusBadge(
              label: 'Guest',
              color: AppColors.amber,
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: context.w(16), vertical: context.h(14)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(context.sp(20)),
        border: Border.all(color: c.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(20),
              fontWeight: AppFontWeights.bold,
              letterSpacing: -0.4,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: context.h(2)),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(11.5),
              fontWeight: AppFontWeights.medium,
              color: c.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.sp(24)),
        side: BorderSide(color: c.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _RowIcon extends StatelessWidget {
  const _RowIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      width: context.w(36),
      height: context.h(36),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(context.sp(12)),
        border: Border.all(color: c.outline),
      ),
      child: Icon(icon, size: context.sp(18), color: c.textSecondary),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(context.w(16), context.h(10), context.w(10), context.h(10)),
          child: Row(
            children: [
              _RowIcon(icon: icon),
              SizedBox(width: context.w(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(14),
                        fontWeight: AppFontWeights.semiBold,
                        color: c.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.h(2)),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(11.5),
                        fontWeight: AppFontWeights.medium,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.w(6)),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: c.toggleActive,
                activeTrackColor: c.toggleActive.withValues(alpha: 0.3),
                inactiveThumbColor: c.textMuted,
                inactiveTrackColor: c.outline,
              ),
            ],
          ),
        ),
        Divider(height: 1, thickness: 1, color: c.outline, indent: 16, endIndent: 16),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isLast = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.w(16),
              context.h(14),
              context.w(14),
              context.h(14),
            ),
            child: Row(
              children: [
                _RowIcon(icon: icon),
                SizedBox(width: context.w(12)),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(14),
                      fontWeight: AppFontWeights.semiBold,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Icon(AppIcons.chevronRight, size: context.sp(20), color: c.textMuted),
              ],
            ),
          ),
        ),
        if (!isLast) Divider(height: 1, thickness: 1, color: c.outline, indent: 16, endIndent: 16),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.w(38),
      height: context.h(4),
      decoration: BoxDecoration(
        color: context.moviq.outline,
        borderRadius: BorderRadius.circular(100),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: context.sp(18),
        fontWeight: AppFontWeights.bold,
        letterSpacing: -0.3,
        color: context.moviq.textPrimary,
      ),
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: context.sp(13.5),
        fontWeight: AppFontWeights.medium,
        height: 1.5,
        color: context.moviq.textSecondary,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.isLast = false});

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: EdgeInsets.symmetric(vertical: context.h(13)),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: c.outline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: context.w(90),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(12.5),
                fontWeight: AppFontWeights.medium,
                color: c.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: context.sp(13.5),
                fontWeight: AppFontWeights.semiBold,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
