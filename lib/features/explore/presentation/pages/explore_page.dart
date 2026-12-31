import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_font_weights.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../shell/presentation/cubit/shell_cubit.dart';
import '../../../shipments/domain/entities/shipment.dart';
import '../../../shipments/presentation/models/create_shipment_args.dart';

/// Catalogue of Moviq services and products.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  final String _category = 'All';
  String _query = '';

  static const List<String> _categories = [
    'All',
    'Delivery',
    'Pickup',
    'Freight',
    'Storage',
    'Products',
  ];

  static final List<_ExploreItem> _items = [
    const _ExploreItem(
      title: 'Same-day Delivery',
      subtitle: 'Door-to-door across Lagos',
      price: r'$3,500',
      eta: 'Today',
      icon: AppIcons.localShipping,
      color: AppColors.pink,
      category: 'Delivery',
      serviceType: ServiceType.delivery,
    ),
    const _ExploreItem(
      title: 'Package Pickup',
      subtitle: 'We collect right at your door',
      price: r'$3,000',
      eta: 'Within 8 hrs',
      icon: AppIcons.inventory2,
      color: AppColors.purple,
      category: 'Pickup',
      serviceType: ServiceType.pickup,
    ),
    const _ExploreItem(
      title: 'Bike Courier',
      subtitle: 'Small parcels, fast lanes',
      price: r'$1,800',
      eta: '2–3 hrs',
      icon: AppIcons.twoWheeler,
      color: AppColors.amber,
      category: 'Delivery',
      serviceType: ServiceType.bike,
    ),
    const _ExploreItem(
      title: 'Bulk Freight',
      subtitle: 'Pallets and heavy cargo',
      price: r'$12,000',
      eta: '2–3 days',
      icon: AppIcons.localShippingOutline,
      color: AppColors.blue,
      category: 'Freight',
      serviceType: ServiceType.freight,
    ),
    const _ExploreItem(
      title: 'Warehousing',
      subtitle: 'Store safely, move anytime',
      price: r'$5,000',
      eta: 'Weekly',
      icon: AppIcons.warehouse,
      color: AppColors.teal,
      category: 'Storage',
      serviceType: ServiceType.storage,
    ),
    const _ExploreItem(
      title: 'Packing Supplies',
      subtitle: 'Boxes, tape and labels',
      price: r'$1,200',
      eta: 'Same day',
      icon: AppIcons.inventory2Outline,
      color: AppColors.green,
      category: 'Products',
      serviceType: ServiceType.delivery,
    ),
    const _ExploreItem(
      title: 'Interstate Delivery',
      subtitle: 'Lagos to anywhere in Nigeria',
      price: r'$9,000',
      eta: '1–2 days',
      icon: AppIcons.route,
      color: AppColors.magenta,
      category: 'Delivery',
      serviceType: ServiceType.delivery,
    ),
    const _ExploreItem(
      title: 'Business Pickup',
      subtitle: 'Scheduled daily collections',
      price: r'$4,500',
      eta: 'Daily',
      icon: AppIcons.storefront,
      color: AppColors.pink,
      category: 'Pickup',
      serviceType: ServiceType.pickup,
    ),
  ];

  static final List<_ServiceItem> _allServiceItems = [
    const _ServiceItem(
      title: 'Same-day Delivery',
      subtitle: 'Door-to-door across Lagos',
      price: r'$3,500',
      eta: 'Today',
      icon: AppIcons.localShipping,
      serviceType: ServiceType.delivery,
    ),
    const _ServiceItem(
      title: 'Package Pickup',
      subtitle: 'We collect right at your door',
      price: r'$3,000',
      eta: 'Within 8 hrs',
      icon: AppIcons.inventory2,
      serviceType: ServiceType.pickup,
    ),
    const _ServiceItem(
      title: 'Bike Courier',
      subtitle: 'Small parcels, fast lanes',
      price: r'$1,800',
      eta: '2–3 hrs',
      icon: AppIcons.twoWheeler,
      serviceType: ServiceType.bike,
    ),
    const _ServiceItem(
      title: 'Bulk Freight',
      subtitle: 'Pallets and heavy cargo',
      price: r'$12,000',
      eta: '2–3 days',
      icon: AppIcons.localShippingOutline,
      serviceType: ServiceType.freight,
    ),
    const _ServiceItem(
      title: 'Warehousing',
      subtitle: 'Store safely, move anytime',
      price: r'$5,000',
      eta: 'Weekly',
      icon: AppIcons.warehouse,
      serviceType: ServiceType.storage,
    ),
    const _ServiceItem(
      title: 'Packing Supplies',
      subtitle: 'Boxes, tape and labels',
      price: r'$1,200',
      eta: 'Same day',
      icon: AppIcons.inventory2Outline,
      serviceType: ServiceType.delivery,
    ),
    const _ServiceItem(
      title: 'Interstate Delivery',
      subtitle: 'Lagos to anywhere in Nigeria',
      price: r'$9,000',
      eta: '1–2 days',
      icon: AppIcons.route,
      serviceType: ServiceType.delivery,
    ),
    const _ServiceItem(
      title: 'Business Pickup',
      subtitle: 'Scheduled daily collections',
      price: r'$4,500',
      eta: 'Daily',
      icon: AppIcons.storefront,
      serviceType: ServiceType.pickup,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_ExploreItem> get _filtered {
    final q = _query.trim().toLowerCase();
    return _items.where((item) {
      final matchesCategory = _category == 'All' || item.category == _category;
      final matchesQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.subtitle.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _openItem(_ExploreItem item) {
    context.push(
      Routes.createShipment,
      extra: CreateShipmentArgs(serviceType: item.serviceType),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;
    final items = _filtered;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              context.w(20),
              context.h(12),
              context.w(20),
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Explore',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        SizedBox(height: context.h(6)),
                        Text(
                          'Find the perfect service for your needs.',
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
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              context.w(20),
              context.h(16),
              context.w(20),
              0,
            ),
            sliver: SliverToBoxAdapter(child: _searchBar(c)),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              context.w(20),
              context.h(26),
              context.w(20),
              context.h(14),
            ),
            sliver: const SliverToBoxAdapter(child: SectionHeader(title: 'Quick actions')),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(child: _quickActions()),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              context.w(20),
              context.h(26),
              context.w(20),
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Services',
                actionLabel: 'See all',
                onAction: () => context.push(Routes.services),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(child: _serviceItems()),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: AppIcons.searchOff,
                title: 'Nothing matches yet',
                message: 'Try another keyword or pick a different category.',
                action: TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                  child: const Text('Clear search'),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                context.w(20),
                context.h(22),
                context.w(20),
                context.h(10),
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Results',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(16),
                            fontWeight: AppFontWeights.bold,
                            color: c.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${items.length} found',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: context.sp(12.5),
                            fontWeight: AppFontWeights.medium,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.h(12)),
                    ...items.map((item) => _CatalogItem(item: item)),
                  ],
                ),
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: context.h(24))),
        ],
      ),
    );
  }

  Widget _searchBar(MoviqColors c) {
    return AppTextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      hint: 'Search services, products, providers',
      prefixIcon: AppIcons.search,
      suffixIcon: _query.isEmpty
          ? null
          : IconButton(
              tooltip: 'Clear search',
              onPressed: _clearSearch,
              icon: Icon(AppIcons.close, size: context.sp(18), color: c.textMuted),
            ),
    );
  }

  Widget _quickActions() {
    final actions = <_QuickAction>[
      _QuickAction(
        label: 'Delivery',
        icon: AppIcons.localShipping,
        color: AppColors.pink,
        onTap: () => _openCreate(ServiceType.delivery),
      ),
      _QuickAction(
        label: 'Pickup',
        icon: AppIcons.inventory2,
        color: AppColors.purple,
        onTap: () => _openCreate(ServiceType.pickup),
      ),
      _QuickAction(
        label: 'Freight',
        icon: AppIcons.localShippingOutline,
        color: AppColors.blue,
        onTap: () => _openCreate(ServiceType.freight),
      ),
      _QuickAction(
        label: 'Storage',
        icon: AppIcons.warehouse,
        color: AppColors.teal,
        onTap: () => _openCreate(ServiceType.storage),
      ),
      _QuickAction(
        label: 'Bike Courier',
        icon: AppIcons.twoWheeler,
        color: AppColors.amber,
        onTap: () => _openCreate(ServiceType.bike),
      ),
    ];

    return SizedBox(
      height: context.h(100),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.w(4)),
        itemCount: actions.length,
        separatorBuilder: (_, _) => SizedBox(width: context.w(10)),
        itemBuilder: (_, index) => SizedBox(
          width: context.w(84),
          child: _QuickActionTile(action: actions[index]),
        ),
      ),
    );
  }

  void _openCreate(ServiceType type) {
    context.push(
      Routes.createShipment,
      extra: CreateShipmentArgs(serviceType: type),
    );
  }

  void _selectTab() {
    context.read<ShellCubit>().select(ShellCubit.explore);
  }

  Widget _serviceItems() {
    final featuredItems = _allServiceItems.take(4).toList();
    const itemWidth = 150.0;

    return SizedBox(
      height: context.h(210),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.w(4)),
        itemCount: featuredItems.length,
        itemBuilder: (_, index) => Padding(
          padding: EdgeInsets.only(right: index == featuredItems.length - 1 ? 0 : context.w(12)),
          child: SizedBox(
            width: context.w(itemWidth),
            child: _ServiceCard(item: featuredItems[index]),
          ),
        ),
      ),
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
          padding: EdgeInsets.symmetric(
            vertical: context.h(14),
            horizontal: context.w(6),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.sp(20)),
            border: Border.all(color: c.outline),
          ),
          child: Column(
            children: [
              Container(
                width: context.w(40),
                height: context.h(40),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(context.sp(14)),
                  border: Border.all(color: c.outline),
                ),
                child: Icon(
                  action.icon,
                  size: context.sp(20),
                  color: action.color,
                ),
              ),
              SizedBox(height: context.h(7)),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(11.5),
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

class _ServiceItem {
  const _ServiceItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.eta,
    required this.icon,
    required this.serviceType,
  });

  final String title;
  final String subtitle;
  final String price;
  final String eta;
  final IconData icon;
  final dynamic serviceType;
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.item});

  final _ServiceItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(context.sp(20)),
      child: InkWell(
        onTap: () => context.push(
          Routes.createShipment,
          extra: CreateShipmentArgs(serviceType: item.serviceType),
        ),
        borderRadius: BorderRadius.circular(context.sp(20)),
        child: Container(
          padding: EdgeInsets.all(context.sp(14)),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(context.sp(20)),
            border: Border.all(color: c.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: context.w(44),
                height: context.h(44),
                decoration: BoxDecoration(
                  color: c.surfaceElevated,
                  borderRadius: BorderRadius.circular(context.sp(14)),
                  border: Border.all(color: c.outline),
                ),
                child: Icon(item.icon, size: context.sp(22), color: c.textSecondary),
              ),
              SizedBox(height: context.h(12)),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(14),
                  fontWeight: AppFontWeights.semiBold,
                  color: c.textPrimary,
                ),
              ),
              SizedBox(height: context.h(4)),
              Text(
                item.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: context.sp(12),
                  fontWeight: AppFontWeights.medium,
                  color: c.textSecondary,
                  height: 1.4,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: context.sp(13),
                        fontWeight: AppFontWeights.bold,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.eta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: context.sp(11),
                      fontWeight: AppFontWeights.medium,
                      color: c.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CatalogItem extends StatelessWidget {
  const _CatalogItem({required this.item});

  final _ExploreItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      margin: EdgeInsets.only(bottom: context.h(12)),
      padding: EdgeInsets.all(context.sp(14)),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(context.sp(20)),
        border: Border.all(color: c.outline),
      ),
      child: Row(
        children: [
          Container(
            width: context.w(44),
            height: context.h(44),
            decoration: BoxDecoration(
              color: c.surfaceElevated,
              borderRadius: BorderRadius.circular(context.sp(14)),
              border: Border.all(color: c.outline),
            ),
            child: Icon(item.icon, size: context.sp(22), color: c.textSecondary),
          ),
          SizedBox(width: context.w(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(14),
                    fontWeight: AppFontWeights.semiBold,
                    color: c.textPrimary,
                  ),
                ),
                SizedBox(height: context.h(2)),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(12),
                    fontWeight: AppFontWeights.medium,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            item.price,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: context.sp(13),
              fontWeight: AppFontWeights.bold,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreItem {
  const _ExploreItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.eta,
    required this.icon,
    required this.color,
    required this.category,
    required this.serviceType,
  });

  final String title;
  final String subtitle;
  final String price;
  final String eta;
  final IconData icon;
  final Color color;
  final String category;
  final dynamic serviceType;
}
