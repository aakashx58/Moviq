import 'package:flutter_test/flutter_test.dart';
import 'package:moviq/features/shipments/domain/entities/shipment.dart';
import 'package:moviq/features/shipments/domain/shipment_pricing.dart';

void main() {
  group('ShipmentPricing', () {
    test('estimates delivery price as base plus per-kg rate', () {
      expect(ShipmentPricing.estimate(ServiceType.delivery, 2), 4200);
      expect(ShipmentPricing.estimate(ServiceType.bike, 0.5), 2050);
      expect(ShipmentPricing.estimate(ServiceType.freight, 10), 13500);
    });

    test('treats invalid weights as zero', () {
      expect(ShipmentPricing.estimate(ServiceType.freight, -5), 12000);
      expect(ShipmentPricing.estimate(ServiceType.freight, double.nan), 12000);
    });
  });
}
