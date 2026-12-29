import 'package:equatable/equatable.dart';

import 'shipment.dart';

/// Input for creating a new shipment.
class CreateShipmentParams extends Equatable {
  const CreateShipmentParams({
    required this.serviceType,
    required this.origin,
    required this.destination,
    required this.recipientName,
    required this.recipientPhone,
    required this.weightKg,
    this.notes = '',
  });

  final ServiceType serviceType;
  final String origin;
  final String destination;
  final String recipientName;
  final String recipientPhone;
  final double weightKg;
  final String notes;

  @override
  List<Object?> get props => [
        serviceType,
        origin,
        destination,
        recipientName,
        recipientPhone,
        weightKg,
        notes,
      ];
}
