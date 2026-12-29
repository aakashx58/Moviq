import 'entities/shipment.dart';

/// Pure domain rule for estimating shipment cost in dollars.
abstract final class ShipmentPricing {
  static double estimate(ServiceType type, double weightKg) {
    final base = switch (type) {
      ServiceType.delivery => 3500.0,
      ServiceType.pickup => 3000.0,
      ServiceType.freight => 12000.0,
      ServiceType.storage => 5000.0,
      ServiceType.bike => 1800.0,
    };
    final perKg = switch (type) {
      ServiceType.delivery => 350.0,
      ServiceType.pickup => 300.0,
      ServiceType.freight => 150.0,
      ServiceType.storage => 100.0,
      ServiceType.bike => 500.0,
    };
    final safeWeight = weightKg.isFinite && weightKg > 0 ? weightKg : 0.0;
    return base + perKg * safeWeight;
  }
}
