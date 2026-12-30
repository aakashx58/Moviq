import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/moviq_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../shell/presentation/cubit/shell_cubit.dart';
import '../../../shipments/domain/entities/shipment.dart';
import '../../../shipments/presentation/cubit/shipment_cubit.dart';
import '../../../shipments/presentation/cubit/shipment_state.dart';
import '../../../shipments/presentation/models/create_shipment_args.dart';
import '../../../shipments/presentation/widgets/shipment_card.dart';

/// Dashboard — mirrors the "Everything moves from Here" reference screen.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ServiceType _serviceType = ServiceType.delivery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<ShipmentCubit>();
      if (!cubit.hasLoadedOnce && !cubit.state.isLoading) {
        cubit.loadShipments();
      }
    });
  }

  void _openCreate({ServiceType? serviceType}) {
    context.push(
      Routes.createShipment,
      extra: CreateShipmentArgs(serviceType: serviceType ?? _serviceType),
    );
  }

  void _selectTab(int index) => context.read<ShellCubit>().select(index);

  void _openProfile() => context.push(Routes.profile);

  void _openNotifications() => context.push(Routes.notifications);

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(context.w(20), context.h(10), context.w(20), context.h(24)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(context, c),
                SizedBox(height: context.h(26)),
                _headline(c),
                SizedBox(height: context.h(20)),
                _searchBar(c),
                SizedBox(height: context.h(26)),
                const SectionHeader(title: 'Quick actions'),
                SizedBox(height: context.h(14)),
                _quickActions(c),
                SizedBox(height: context.h(26)),
                _bookingCard(c),
                SizedBox(height: context.h(26)),
                _activeShipments(context),
                SizedBox(height: context.h(28)),
                Center(
                  child: Text(
                    'Moviq · Everything moves with Moviq.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(11.5),
                      fontWeight: AppFontWeights.medium,
                      color: c.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header
  // ---------------------------------------------------------------------------

  Widget _header(BuildContext context, MoviqColors c) {
    return BlocSelector<AuthCubit, AuthState, AuthUser>(
      selector: (state) =>
          state is AuthAuthenticated ? state.user : const AuthUser.guest(),
      builder: (context, user) {
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR LOCATION',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(10),
                      fontWeight: AppFontWeights.semiBold,
                      letterSpacing: 1.2,
                      color: c.textMuted,
                    ),
                  ),
                  SizedBox(height: context.h(5)),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(15),
                            fontWeight: AppFontWeights.semiBold,
                            letterSpacing: -0.2,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(width: context.w(6)),
                      Icon(AppIcons.locationOn, size: context.sp(15), color: c.brand),
                    ],
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: 'Open profile',
              child: GestureDetector(
                onTap: _openProfile,
                child: Container(
                  width: context.w(44),
                  height: context.h(44),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(context.sp(15)),
                    border: Border.all(color: c.brand.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(14),
                      fontWeight: AppFontWeights.bold,
                      color: c.brand,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: context.w(10)),
            MoviqIconButton(
              icon: AppIcons.notificationsNone,
              tooltip: 'Notifications',
              onTap: _openNotifications,
            ),
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Headline
  // ---------------------------------------------------------------------------

  Widget _headline(MoviqColors c) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: context.sp(32),
          fontWeight: AppFontWeights.bold,
          height: 1.18,
          letterSpacing: -1.2,
          color: c.textPrimary,
        ),
        children: [
          const TextSpan(text: 'Everything moves '),
          const WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3),
              child: Icon(
                AppIcons.viewInAr,
                size: 29,
                color: AppColors.green,
              ),
            ),
          ),
          const TextSpan(text: '\n'),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(right: 9),
              child: Icon(AppIcons.route, size: 28, color: c.brand),
            ),
          ),
          const TextSpan(text: 'from Here'),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  Widget _searchBar(MoviqColors c) {
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(18)),
      child: InkWell(
        onTap: () => _selectTab(ShellCubit.explore),
        borderRadius: BorderRadius.circular(context.sp(18)),
        child: Container(
          height: context.h(54),
          padding: EdgeInsets.symmetric(horizontal: context.w(16)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(18)),
            border: Border.all(color: c.outline),
          ),
          child: Row(
            children: [
              Icon(AppIcons.search, size: context.sp(21), color: c.textMuted),
              SizedBox(width: context.w(10)),
              Expanded(
                child: Text(
                  'Search products, services, providers...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(13.5),
                    fontWeight: AppFontWeights.medium,
                    color: c.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Quick actions
  // ---------------------------------------------------------------------------

  Widget _quickActions(MoviqColors c) {
    final actions = <_QuickAction>[
      _QuickAction(
        label: 'Delivery',
        icon: AppIcons.localShipping,
        color: AppColors.pink,
        onTap: () {
          setState(() => _serviceType = ServiceType.delivery);
          _openCreate(serviceType: ServiceType.delivery);
        },
      ),
      _QuickAction(
        label: 'Pickup',
        icon: AppIcons.inventory2,
        color: AppColors.purple,
        onTap: () {
          setState(() => _serviceType = ServiceType.pickup);
          _openCreate(serviceType: ServiceType.pickup);
        },
      ),
      _QuickAction(
        label: 'Products',
        icon: AppIcons.shoppingBag,
        color: AppColors.amber,
        onTap: () => _selectTab(ShellCubit.explore),
      ),
      _QuickAction(
        label: 'Search',
        icon: AppIcons.search,
        color: AppColors.blue,
        onTap: () => _selectTab(ShellCubit.explore),
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) SizedBox(width: context.w(10)),
          Expanded(child: _QuickActionTile(action: actions[i])),
        ],
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Pickup / Delivery booking card
  // ---------------------------------------------------------------------------

  Widget _bookingCard(MoviqColors c) {
    final isPickup = _serviceType == ServiceType.pickup;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _ModeTab(
              label: 'Pickup',
              active: isPickup,
              onTap: () => setState(() => _serviceType = ServiceType.pickup),
            ),
            SizedBox(width: context.w(22)),
            _ModeTab(
              label: 'Delivery',
              active: !isPickup,
              onTap: () => setState(() => _serviceType = ServiceType.delivery),
            ),
            const Spacer(),
            Icon(AppIcons.tune, size: context.sp(18), color: c.textMuted),
          ],
        ),
        SizedBox(height: context.h(14)),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                _LocationCard(
                  label: 'FROM',
                  value: 'Pickup location',
                  icon: AppIcons.myLocation,
                  muted: true,
                  onTap: () => _openCreate(serviceType: _serviceType),
                ),
                SizedBox(height: context.h(14)),
                _LocationCard(
                  label: 'TO',
                  value: 'Where to?',
                  icon: AppIcons.add,
                  muted: true,
                  onTap: () => _openCreate(serviceType: _serviceType),
                ),
              ],
            ),
            Positioned(
              left: context.w(22),
              top: context.h(50),
              child: Container(
                width: context.w(34),
                height: context.h(28),
                decoration: BoxDecoration(
                  color: c.surfaceHigh,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: c.background, width: 3),
                ),
                child: const Icon(
                  AppIcons.localShipping,
                  size: 14,
                  color: AppColors.green,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: context.h(16)),
        BrandButton(
          label: 'Continue',
          icon: AppIcons.arrowForward,
          onPressed: () => _openCreate(serviceType: _serviceType),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Active shipments
  // ---------------------------------------------------------------------------

  Widget _activeShipments(BuildContext context) {
    return BlocBuilder<ShipmentCubit, ShipmentState>(
      builder: (context, state) {
        final active = state.activeShipments;

        if (state.isLoading && state.shipments.isEmpty) {
          return Padding(
            padding: EdgeInsets.only(top: context.h(8)),
            child: Center(
              child: SizedBox(
                width: context.w(22),
                height: context.h(22),
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: context.moviq.brand,
                ),
              ),
            ),
          );
        }

        if (active.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Active shipments',
              actionLabel: 'See all',
              onAction: () => _selectTab(ShellCubit.orders),
            ),
            SizedBox(height: context.h(12)),
            for (final shipment in active.take(2)) ...[
              ShipmentCard(
                shipment: shipment,
                onTap: () => context.push(
                      '${Routes.shipmentDetail}/${shipment.id}',
                    ),
              ),
              SizedBox(height: context.h(12)),
            ],
          ],
        );
      },
    );
  }
}

class _QuickAction {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(20)),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(context.sp(20)),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: context.h(14), horizontal: context.w(6)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(20)),
            border: Border.all(color: c.outline),
          ),
          child: Column(
            children: [
              Container(
                width: context.w(44),
                height: context.h(44),
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(context.sp(15)),
                ),
                child: Icon(action.icon, size: context.sp(22), color: action.color),
              ),
              SizedBox(height: context.h(9)),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(12),
                  fontWeight: AppFontWeights.semiBold,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(15),
              fontWeight: active ? AppFontWeights.bold : AppFontWeights.medium,
              letterSpacing: -0.2,
              color: active ? c.textPrimary : c.textMuted,
            ),
          ),
          SizedBox(height: context.h(6)),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            height: 3,
            width: active ? context.w(22) : 0,
            decoration: BoxDecoration(
              color: c.brand,
              borderRadius: BorderRadius.circular(context.sp(3)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(22)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.sp(22)),
        child: Container(
          padding: EdgeInsets.fromLTRB(context.w(16), context.h(14), context.w(12), context.h(14)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(22)),
            border: Border.all(color: c.outline),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(10),
                        fontWeight: AppFontWeights.semiBold,
                        letterSpacing: 1.2,
                        color: c.textMuted,
                      ),
                    ),
                    SizedBox(height: context.h(5)),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(15),
                        fontWeight: AppFontWeights.semiBold,
                        color: muted ? c.textSecondary : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.w(10)),
              Container(
                width: context.w(36),
                height: context.h(36),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.outline),
                ),
                child: Icon(icon, size: context.sp(18), color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
