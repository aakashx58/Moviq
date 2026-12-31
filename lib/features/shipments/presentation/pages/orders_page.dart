import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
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
    context.push('${Routes.shipmentDetail}/${shipment.id}');
  }

  void _openCreate() {
    context.push(Routes.createShipment);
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
                padding: EdgeInsets.fromLTRB(context.w(20), context.h(12), context.w(20), 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Orders', style: Theme.of(context).textTheme.headlineMedium),
                          SizedBox(height: context.h(6)),
                          Text(
                            'Every shipment, one clean view.',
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
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.w(20)),
                child: TextField(
                  controller: _searchController,
                  onChanged: cubit.search,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(14.5),
                    fontWeight: AppFontWeights.medium,
                    color: c.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search tracking number, city or recipient',
                    prefixIcon: Icon(AppIcons.search, size: context.sp(20), color: c.textMuted),
                    border: _border(c.outline),
                    enabledBorder: _border(c.outline),
                    focusedBorder: _border(c.brand, width: 1.6),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: context.w(16),
                      vertical: context.h(16),
                    ),
                    filled: true,
                    fillColor: c.surface,
                  ),
                ),
              ),
              SizedBox(height: context.h(12)),
              SizedBox(
                height: context.h(40),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: context.w(20)),
                  itemCount: ShipmentsFilter.values.length,
                  separatorBuilder: (_, _) => SizedBox(width: context.w(8)),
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
              SizedBox(height: context.h(6)),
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

  OutlineInputBorder _border(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.sp(18)),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _buildBody(BuildContext context, ShipmentState state) {
    final cubit = context.read<ShipmentCubit>();
    final c = context.moviq;

    if (state.isLoading && state.shipments.isEmpty) {
      return Center(child: CircularProgressIndicator(color: c.brand));
    }

    if (state.errorMessage != null && state.shipments.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: context.w(20)),
        children: [
          SizedBox(height: context.h(48)),
          EmptyState(
            icon: AppIcons.searchOff,
            title: 'Could not load shipments',
            message: state.errorMessage!,
            action: BrandButton(
              label: 'Try again',
              expanded: false,
              height: context.h(48),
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
        padding: EdgeInsets.symmetric(horizontal: context.w(20)),
        children: [
          SizedBox(height: context.h(40)),
          EmptyState(
            icon: hasAnyShipments ? AppIcons.filterAltOff : AppIcons.receiptLong,
            title: hasAnyShipments ? 'No matching shipments' : 'No shipments yet',
            message: hasAnyShipments
                ? 'Try a different filter or search term.'
                : 'Create a delivery or pickup and it will show up here.',
            action: hasAnyShipments
                ? null
                : BrandButton(
                    label: 'New shipment',
                    expanded: false,
                    height: context.h(48),
                    icon: AppIcons.add,
                    onPressed: _openCreate,
                  ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(context.w(20), context.h(8), context.w(20), context.h(24)),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => SizedBox(height: context.h(12)),
      itemBuilder: (context, index) {
        final shipment = filtered[index];
        return ShipmentCard(shipment: shipment, onTap: () => _openDetails(shipment));
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.active, required this.onTap});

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
          padding: EdgeInsets.symmetric(horizontal: context.w(16), vertical: context.h(10)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: active ? c.brand : c.outline),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(12.5),
              fontWeight: AppFontWeights.semiBold,
              color: active ? c.onBrand : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
