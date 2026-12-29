import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/section_header.dart';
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
  String _category = 'All';
  String _query = '';

  static const List<String> _categories = [
    'All',
    'Delivery',
    'Pickup',
    'Freight',
    'Storage',
    'Products',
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
    Navigator.of(context).pushNamed(
      Routes.createShipment,
      arguments: CreateShipmentArgs(serviceType: item.serviceType),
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explore',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Services and products for every kind of move.',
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
                    onChanged: (value) => setState(() => _query = value),
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search services, products, providers',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: c.textMuted,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: c.textMuted,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    return _CategoryChip(
                      label: category,
                      active: _category == category,
                      onTap: () => setState(() => _category = category),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _PromoBanner(
                onTap: () => Navigator.of(context).pushNamed(
                  Routes.createShipment,
                  arguments: const CreateShipmentArgs(
                    serviceType: ServiceType.delivery,
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            sliver: SliverToBoxAdapter(
              child: SectionHeader(
                title: 'Services & products',
                trailing: Text(
                  '${items.length} available',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.textMuted,
                  ),
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing matches yet',
                message: 'Try another keyword or pick a different category.',
                action: TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _query = '';
                      _category = 'All';
                    });
                  },
                  child: Text(
                    'Reset filters',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.brand,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.crossAxisExtent;
                  final columns = width >= 900
                      ? 4
                      : (width >= 560 ? 3 : 2);
                  return SliverGrid(
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 174,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final item = items[index];
                      return _ExploreCard(
                        item: item,
                        onTap: () => _openItem(item),
                      );
                    }, childCount: items.length),
                  );
                },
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
  final ServiceType serviceType;
}

const List<_ExploreItem> _items = [
  _ExploreItem(
    title: 'Same-day Delivery',
    subtitle: 'Door-to-door across Lagos',
    price: 'From ₦3,500',
    eta: 'Today',
    icon: Icons.local_shipping_rounded,
    color: AppColors.pink,
    category: 'Delivery',
    serviceType: ServiceType.delivery,
  ),
  _ExploreItem(
    title: 'Package Pickup',
    subtitle: 'We collect right at your door',
    price: 'From ₦3,000',
    eta: 'Within 8 hrs',
    icon: Icons.inventory_2_rounded,
    color: AppColors.purple,
    category: 'Pickup',
    serviceType: ServiceType.pickup,
  ),
  _ExploreItem(
    title: 'Bike Courier',
    subtitle: 'Small parcels, fast lanes',
    price: 'From ₦1,800',
    eta: '2–3 hrs',
    icon: Icons.two_wheeler_rounded,
    color: AppColors.amber,
    category: 'Delivery',
    serviceType: ServiceType.bike,
  ),
  _ExploreItem(
    title: 'Bulk Freight',
    subtitle: 'Pallets and heavy cargo',
    price: 'From ₦12,000',
    eta: '2–3 days',
    icon: Icons.local_shipping_outlined,
    color: AppColors.blue,
    category: 'Freight',
    serviceType: ServiceType.freight,
  ),
  _ExploreItem(
    title: 'Warehousing',
    subtitle: 'Store safely, move anytime',
    price: 'From ₦5,000',
    eta: 'Weekly',
    icon: Icons.warehouse_rounded,
    color: AppColors.teal,
    category: 'Storage',
    serviceType: ServiceType.storage,
  ),
  _ExploreItem(
    title: 'Packing Supplies',
    subtitle: 'Boxes, tape and labels',
    price: 'From ₦1,200',
    eta: 'Same day',
    icon: Icons.inventory_2_outlined,
    color: AppColors.green,
    category: 'Products',
    serviceType: ServiceType.delivery,
  ),
  _ExploreItem(
    title: 'Interstate Delivery',
    subtitle: 'Lagos to anywhere in Nigeria',
    price: 'From ₦9,000',
    eta: '1–2 days',
    icon: Icons.route_rounded,
    color: AppColors.magenta,
    category: 'Delivery',
    serviceType: ServiceType.delivery,
  ),
  _ExploreItem(
    title: 'Business Pickup',
    subtitle: 'Scheduled daily collections',
    price: 'From ₦4,500',
    eta: 'Daily',
    icon: Icons.storefront_rounded,
    color: AppColors.pink,
    category: 'Pickup',
    serviceType: ServiceType.pickup,
  ),
];

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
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

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [c.brand, AppColors.brandDeep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need it moved today?',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: c.onBrand,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Book a courier in under a minute — we handle the rest.',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                    color: c.onBrand.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: c.onBrand,
            borderRadius: BorderRadius.circular(100),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(100),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                child: Text(
                  'Book now',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.brand,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExploreCard extends StatelessWidget {
  const _ExploreCard({required this.item, required this.onTap});

  final _ExploreItem item;
  final VoidCallback onTap;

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
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(item.icon, size: 20, color: item.color),
              ),
              const SizedBox(height: 10),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                  color: c.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    color: c.textMuted,
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.brand,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    item.eta,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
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
