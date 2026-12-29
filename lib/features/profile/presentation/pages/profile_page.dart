import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/moviq_app_bar.dart';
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
    final navigator = Navigator.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final c = dialogContext.moviq;
        return AlertDialog(
          backgroundColor: c.surfaceElevated,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
          contentPadding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
          title: Text(
            user.isGuest ? 'Exit guest session?' : 'Log out of Moviq?',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w700,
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
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: BrandButton(
                      label: 'Stay',
                      variant: BrandButtonVariant.surface,
                      height: 48,
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BrandButton(
                      label: user.isGuest ? 'Exit' : 'Log out',
                      variant: BrandButtonVariant.danger,
                      height: 48,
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
    navigator.pushNamedAndRemoveUntil(Routes.onboarding, (_) => false);
  }

  void _showSheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final c = sheetContext.moviq;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              border: Border.all(color: c.outline),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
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
          const SizedBox(height: 18),
          const _SheetTitle(title: 'Personal information'),
          const SizedBox(height: 14),
          if (user.isGuest)
            const _SheetBody(
              text:
                  'You are exploring Moviq as a guest. Sign in to manage your personal details and sync your shipments.',
            )
          else ...[
            _InfoRow(label: 'Name', value: user.name),
            _InfoRow(label: 'Email', value: user.email),
            _InfoRow(
              label: 'Phone',
              value: user.phone.isEmpty ? 'Not provided' : user.phone,
            ),
            _InfoRow(label: 'Location', value: user.location, isLast: true),
          ],
          const SizedBox(height: 18),
          Builder(
            builder: (sheetContext) => BrandButton(
              label: 'Close',
              variant: BrandButtonVariant.surface,
              height: 50,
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
          const SizedBox(height: 18),
          const _SheetTitle(title: 'Help & support'),
          const SizedBox(height: 10),
          const _SheetBody(
            text:
                'Questions about a shipment, a refund or a rider? Our team replies within minutes.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.outline),
            ),
            child: Row(
              children: [
                Icon(Icons.mail_outline_rounded, size: 18, color: c.brand),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppConstants.supportEmail,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Builder(
            builder: (sheetContext) => BrandButton(
              label: 'Close',
              variant: BrandButtonVariant.surface,
              height: 50,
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
          const SizedBox(height: 22),
          const MoviqLogo(size: 76, radius: 22, showGlow: true),
          const SizedBox(height: 16),
          Text(
            AppConstants.appName,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            AppConstants.tagline,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Version ${AppConstants.appVersion}',
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 22),
          Builder(
            builder: (sheetContext) => BrandButton(
              label: 'Close',
              variant: BrandButtonVariant.surface,
              height: 50,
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

    return Scaffold(
      appBar: const MoviqAppBar(title: 'Profile'),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState is AuthAuthenticated
              ? authState.user
              : const AuthUser.guest();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileHeader(user: user),
                    const SizedBox(height: 16),
                    BlocBuilder<ShipmentCubit, ShipmentState>(
                      builder: (context, state) => Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: 'Total',
                              value: '${state.totalCount}',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatCard(
                              label: 'Active',
                              value: '${state.activeCount}',
                            ),
                          ),
                          const SizedBox(width: 10),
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
                      const SizedBox(height: 16),
                      BrandButton(
                        label: 'Sign in to sync your moves',
                        icon: Icons.login_rounded,
                        onPressed: () => Navigator.of(
                          context,
                        ).pushNamedAndRemoveUntil(Routes.login, (_) => false),
                      ),
                    ],
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'Settings'),
                    const SizedBox(height: 12),
                    _SettingsGroup(
                      children: [
                        BlocBuilder<ThemeCubit, ThemeMode>(
                          builder: (context, mode) {
                            final isDark = mode == ThemeMode.dark;
                            return _ToggleRow(
                              icon: Icons.dark_mode_outlined,
                              title: 'Dark appearance',
                              subtitle: isDark
                                  ? 'Moviq signature dark theme'
                                  : 'Light theme enabled',
                              value: isDark,
                              onChanged: (_) =>
                                  context.read<ThemeCubit>().toggle(),
                            );
                          },
                        ),
                        _ToggleRow(
                          icon: Icons.notifications_active_outlined,
                          title: 'Notifications',
                          subtitle: 'Shipment updates and rider messages',
                          value: _notificationsEnabled,
                          onChanged: (value) =>
                              setState(() => _notificationsEnabled = value),
                        ),
                        _ActionRow(
                          icon: Icons.person_outline_rounded,
                          title: 'Personal information',
                          onTap: () => _showPersonalInfo(context, user),
                        ),
                        _ActionRow(
                          icon: Icons.support_agent_rounded,
                          title: 'Help & support',
                          onTap: () => _showSupport(context),
                        ),
                        _ActionRow(
                          icon: Icons.info_outline_rounded,
                          title: 'About Moviq',
                          isLast: true,
                          onTap: () => _showAbout(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    BrandButton(
                      label: user.isGuest ? 'Exit guest session' : 'Log out',
                      variant: BrandButtonVariant.outline,
                      icon: Icons.logout_rounded,
                      onPressed: () => _confirmLogout(context, user),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Moviq v${AppConstants.appVersion} · ${AppConstants.tagline}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTheme.fontFamily,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.brandSoft,
              shape: BoxShape.circle,
              border: Border.all(
                color: c.brand.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: Text(
              user.initials,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: c.brand,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.isGuest ? 'Guest user' : user.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.isGuest
                      ? 'Explore Moviq without an account'
                      : user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: c.textSecondary,
                  ),
                ),
                if (user.phone.isNotEmpty && !user.isGuest) ...[
                  const SizedBox(height: 2),
                  Text(
                    user.phone,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(
            label: user.isGuest ? 'Guest' : 'Verified',
            color: user.isGuest ? AppColors.amber : AppColors.green,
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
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
        borderRadius: BorderRadius.circular(24),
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
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.outline),
      ),
      child: Icon(icon, size: 18, color: c.textSecondary),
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
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            children: [
              _RowIcon(icon: icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Switch(
                value: value,
                onChanged: onChanged,
                activeThumbColor: c.onBrand,
                activeTrackColor: c.brand,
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
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                _RowIcon(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 20, color: c.textMuted),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: c.outline,
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 4,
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
        fontSize: 18,
        fontWeight: FontWeight.w700,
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
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: context.moviq.textSecondary,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(bottom: BorderSide(color: c.outline)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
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
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
