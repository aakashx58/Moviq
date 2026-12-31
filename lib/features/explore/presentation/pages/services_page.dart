import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weights.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/moviq_app_bar.dart';
import '../../../shipments/domain/entities/shipment.dart';
import '../../../shipments/presentation/models/create_shipment_args.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  static const List<_ServiceItem> _items = [
    _ServiceItem(
      title: 'Same-day Delivery',
      subtitle: 'Door-to-door across Lagos',
      price: r'$3,500',
      eta: 'Today',
      icon: AppIcons.localShipping,
      color: AppColors.pink,
      serviceType: ServiceType.delivery,
    ),
    _ServiceItem(
      title: 'Package Pickup',
      subtitle: 'We collect right at your door',
      price: r'$3,000',
      eta: 'Within 8 hrs',
      icon: AppIcons.inventory2,
      color: AppColors.purple,
      serviceType: ServiceType.pickup,
    ),
    _ServiceItem(
      title: 'Bike Courier',
      subtitle: 'Small parcels, fast lanes',
      price: r'$1,800',
      eta: '2–3 hrs',
      icon: AppIcons.twoWheeler,
      color: AppColors.amber,
      serviceType: ServiceType.bike,
    ),
    _ServiceItem(
      title: 'Bulk Freight',
      subtitle: 'Pallets and heavy cargo',
      price: r'$12,000',
      eta: '2–3 days',
      icon: AppIcons.localShippingOutline,
      color: AppColors.blue,
      serviceType: ServiceType.freight,
    ),
    _ServiceItem(
      title: 'Warehousing',
      subtitle: 'Store safely, move anytime',
      price: r'$5,000',
      eta: 'Weekly',
      icon: AppIcons.warehouse,
      color: AppColors.teal,
      serviceType: ServiceType.storage,
    ),
    _ServiceItem(
      title: 'Packing Supplies',
      subtitle: 'Boxes, tape and labels',
      price: r'$1,200',
      eta: 'Same day',
      icon: AppIcons.inventory2Outline,
      color: AppColors.green,
      serviceType: ServiceType.delivery,
    ),
    _ServiceItem(
      title: 'Interstate Delivery',
      subtitle: 'Lagos to anywhere in Nigeria',
      price: r'$9,000',
      eta: '1–2 days',
      icon: AppIcons.route,
      color: AppColors.magenta,
      serviceType: ServiceType.delivery,
    ),
    _ServiceItem(
      title: 'Business Pickup',
      subtitle: 'Scheduled daily collections',
      price: r'$4,500',
      eta: 'Daily',
      icon: AppIcons.storefront,
      color: AppColors.pink,
      serviceType: ServiceType.pickup,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.moviq;

    return Scaffold(
      appBar: MoviqAppBar(title: 'All Services'),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                context.w(20),
                context.h(20),
                context.w(20),
                context.h(24),
              ),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Choose the service you need',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: context.sp(18),
                    fontWeight: AppFontWeights.semiBold,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverToBoxAdapter(
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: context.w(12),
                    mainAxisSpacing: context.h(12),
                    childAspectRatio: 0.82,
                  ),
                  itemCount: _items.length,
                  itemBuilder: (_, index) => _ServiceCard(item: _items[index]),
                ),
              ),
            ),
          ],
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
    required this.color,
    required this.serviceType,
  });

  final String title;
  final String subtitle;
  final String price;
  final String eta;
  final IconData icon;
  final Color color;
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
                  color: item.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(context.sp(14)),
                ),
                child: Icon(item.icon, size: context.sp(22), color: item.color),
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
