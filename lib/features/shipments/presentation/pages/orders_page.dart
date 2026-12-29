import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brand_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/entities/shipment.dart';
import '../cubit/shipment_cubit.dart';
import '../cubit/shipment_state.dart';
import '../widgets/shipment_card.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final _searchController = TextEditingController();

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    return context.read<ShipmentCubit>().loadShipments(silent: true);
  }

  void _openDetails(Shipment shipment) {
    Navigator.of(context).pushNamed(
      Routes.shipmentDetail,
      arguments: shipment.id,
    );
  }

  void _openCreate() {
    Navigator.of(context).pushNamed(Routes.createShipment);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<ShipmentCubit, ShipmentState>(
        builder: (context, state) {
          final cubit = context.read<ShipmentCubit>();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Orders',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Every shipment, one clean view.',
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: c.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      onChanged: cubit.search,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: c.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search tracking number, city or recipient',
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: c.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: ShipmentsFilter.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = ShipmentsFilter.values[index];
                    return _FilterChip(
                      label: filter.label,
                      active: state.filter == filter,
                      onTap: () => cubit.setFilter(filter),
                    );
                  },
                ),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  color: c.brand,
                  backgroundColor: c.surfaceElevated,
                  child: _buildBody(context, state),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ShipmentState state) {
    final cubit = context.read<ShipmentCubit>();
    final c = context.moviq;

    if (state.isLoading && state.shipments.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: c.brand),
      );
    }

    if (state.errorMessage != null && state.shipments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 48),
          EmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load shipments',
            message: state.errorMessage!,
            action: BrandButton(
              label: 'Try again',
              expanded: false,
              height: 48,
              onPressed: cubit.loadShipments,
            ),
          ),
        ],
      );
    }

    final filtered = state.filteredShipments;

    if (filtered.isEmpty) {
      final hasAnyShipments = state.shipments.isNotEmpty;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 40),
          EmptyState(
            icon: hasAnyShipments
                ? Icons.filter_alt_off_rounded
                : Icons.receipt_long_rounded,
            title: hasAnyShipments
                ? 'No matching shipments'
                : 'No shipments yet',
            message: hasAnyShipments
                ? 'Try a different filter or search term.'
                : 'Create a delivery or pickup and it will show up here.',
            action: hasAnyShipments
                ? null
                : BrandButton(
                    label: 'New shipment',
                    expanded: false,
                    height: 48,
                    icon: Icons.add_rounded,
                    onPressed: _openCreate,
                  ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final shipment = filtered[index];
        return ShipmentCard(
          shipment: shipment,
          onTap: () => _openDetails(shipment),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

    return Material(
      color: active ? c.brand : c.surface,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: active ? c.brand : c.outline),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
              color: active ? c.onBrand : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
