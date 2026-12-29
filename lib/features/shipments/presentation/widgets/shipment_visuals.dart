import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/shipment.dart';

/// Presentation-level mappings from domain enums to colors and icons.
Color statusColor(ShipmentStatus status) => switch (status) {
      ShipmentStatus.pending => AppColors.amber,
      ShipmentStatus.pickedUp => AppColors.purple,
      ShipmentStatus.inTransit => AppColors.blue,
      ShipmentStatus.outForDelivery => AppColors.brand,
      ShipmentStatus.delivered => AppColors.green,
      ShipmentStatus.cancelled => AppColors.danger,
    };

IconData serviceIcon(ServiceType type) => switch (type) {
      ServiceType.delivery => Icons.local_shipping_rounded,
      ServiceType.pickup => Icons.inventory_2_rounded,
      ServiceType.freight => Icons.local_shipping_outlined,
      ServiceType.storage => Icons.warehouse_rounded,
      ServiceType.bike => Icons.two_wheeler_rounded,
    };

Color serviceColor(ServiceType type) => switch (type) {
      ServiceType.delivery => AppColors.pink,
      ServiceType.pickup => AppColors.purple,
      ServiceType.freight => AppColors.blue,
      ServiceType.storage => AppColors.teal,
      ServiceType.bike => AppColors.amber,
    };
