import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_icons.dart';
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
      ServiceType.delivery => AppIcons.localShipping,
      ServiceType.pickup => AppIcons.inventory2,
      ServiceType.freight => AppIcons.localShippingOutline,
      ServiceType.storage => AppIcons.warehouse,
      ServiceType.bike => AppIcons.twoWheeler,
    };

Color serviceColor(ServiceType type) => switch (type) {
      ServiceType.delivery => AppColors.pink,
      ServiceType.pickup => AppColors.purple,
      ServiceType.freight => AppColors.blue,
      ServiceType.storage => AppColors.teal,
      ServiceType.bike => AppColors.amber,
    };
