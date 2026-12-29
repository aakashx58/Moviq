import '../../domain/entities/shipment.dart';

/// Optional prefill when opening the New Shipment page.
class CreateShipmentArgs {
  const CreateShipmentArgs({
    this.serviceType = ServiceType.delivery,
    this.origin = '',
    this.destination = '',
    this.recipientName = '',
    this.recipientPhone = '',
  });

  final ServiceType serviceType;
  final String origin;
  final String destination;
  final String recipientName;
  final String recipientPhone;
}
