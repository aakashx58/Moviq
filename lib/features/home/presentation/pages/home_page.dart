import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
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
    Navigator.of(context).pushNamed(
      Routes.createShipment,
      arguments: CreateShipmentArgs(serviceType: serviceType ?? _serviceType),
    );
  }

  void _selectTab(int index) => context.read<ShellCubit>().select(index);

  void _openProfile() => Navigator.of(context).pushNamed(Routes.profile);

  void _showNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('You are all caught up — no new notifications.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(context, c),
                const SizedBox(height: 26),
                _headline(c),
                const SizedBox(height: 20),
                _searchBar(c),
                const SizedBox(height: 26),
                const SectionHeader(title: 'Quick actions'),
                const SizedBox(height: 14),
                _quickActions(c),
                const SizedBox(height: 26),
                _bookingCard(c),
                const SizedBox(height: 26),
                _activeShipments(context),
                const SizedBox(height: 28),
                Center(
                  child: Text(
                    'Moviq · Everything moves with Moviq.',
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
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: c.textMuted,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(Icons.location_on_rounded, size: 15, color: c.brand),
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
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: c.brand.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    user.initials,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.brand,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            MoviqIconButton(
              icon: Icons.notifications_none_rounded,
              tooltip: 'Notifications',
              badge: true,
              onTap: _showNotifications,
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
          fontSize: 32,
          fontWeight: FontWeight.w700,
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
                Icons.view_in_ar_rounded,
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
              child: Icon(Icons.route_rounded, size: 28, color: c.brand),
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
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _selectTab(ShellCubit.explore),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: c.outline),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 21, color: c.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search products, services, providers...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13.5,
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
  }

  // ---------------------------------------------------------------------------
  // Quick actions
  // ---------------------------------------------------------------------------

  Widget _quickActions(MoviqColors c) {
    final actions = <_QuickAction>[
      _QuickAction(
        label: 'Delivery',
        icon: Icons.local_shipping_rounded,
        color: AppColors.pink,
        onTap: () {
          setState(() => _serviceType = ServiceType.delivery);
          _openCreate(serviceType: ServiceType.delivery);
        },
      ),
      _QuickAction(
        label: 'Pickup',
        icon: Icons.inventory_2_rounded,
        color: AppColors.purple,
        onTap: () {
          setState(() => _serviceType = ServiceType.pickup);
          _openCreate(serviceType: ServiceType.pickup);
        },
      ),
      _QuickAction(
        label: 'Products',
        icon: Icons.shopping_bag_rounded,
        color: AppColors.amber,
        onTap: () => _selectTab(ShellCubit.explore),
      ),
      _QuickAction(
        label: 'Search',
        icon: Icons.search_rounded,
        color: AppColors.blue,
        onTap: () => _selectTab(ShellCubit.explore),
      ),
    ];

    return Row(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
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
            const SizedBox(width: 22),
            _ModeTab(
              label: 'Delivery',
              active: !isPickup,
              onTap: () => setState(() => _serviceType = ServiceType.delivery),
            ),
            const Spacer(),
            Icon(Icons.tune_rounded, size: 18, color: c.textMuted),
          ],
        ),
        const SizedBox(height: 14),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                _LocationCard(
                  label: 'FROM',
                  value: 'Pickup location',
                  icon: Icons.my_location_rounded,
                  muted: true,
                  onTap: () => _openCreate(serviceType: _serviceType),
                ),
                const SizedBox(height: 14),
                _LocationCard(
                  label: 'TO',
                  value: 'Where to?',
                  icon: Icons.add_rounded,
                  muted: true,
                  onTap: () => _openCreate(serviceType: _serviceType),
                ),
              ],
            ),
            Positioned(
              left: 22,
              top: 50,
              child: Container(
                width: 34,
                height: 28,
                decoration: BoxDecoration(
                  color: c.surfaceHigh,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: c.background, width: 3),
                ),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  size: 14,
                  color: AppColors.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        BrandButton(
          label: 'Continue',
          icon: Icons.arrow_forward_rounded,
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
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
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
            const SizedBox(height: 12),
            for (final shipment in active.take(2)) ...[
              ShipmentCard(
                shipment: shipment,
                onTap: () => Navigator.of(context)
                    .pushNamed(Routes.shipmentDetail, arguments: shipment.id),
              ),
              const SizedBox(height: 12),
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
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.outline),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(action.icon, size: 22, color: action.color),
              ),
              const SizedBox(height: 9),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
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
              fontSize: 15,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: -0.2,
              color: active ? c.textPrimary : c.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            height: 3,
            width: active ? 22 : 0,
            decoration: BoxDecoration(
              color: c.brand,
              borderRadius: BorderRadius.circular(3),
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
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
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
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: c.textMuted,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: muted ? c.textSecondary : c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.outline),
                ),
                child: Icon(icon, size: 18, color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
