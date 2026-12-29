import 'package:equatable/equatable.dart';

enum ShipmentStatus {
  pending,
  pickedUp,
  inTransit,
  outForDelivery,
  delivered,
  cancelled,
}

extension ShipmentStatusX on ShipmentStatus {
  String get label => switch (this) {
        ShipmentStatus.pending => 'Pending',
        ShipmentStatus.pickedUp => 'Picked up',
        ShipmentStatus.inTransit => 'In transit',
        ShipmentStatus.outForDelivery => 'Out for delivery',
        ShipmentStatus.delivered => 'Delivered',
        ShipmentStatus.cancelled => 'Cancelled',
      };

  bool get isActive =>
      this != ShipmentStatus.delivered && this != ShipmentStatus.cancelled;
}

enum ServiceType { delivery, pickup, freight, storage, bike }

extension ServiceTypeX on ServiceType {
  String get label => switch (this) {
        ServiceType.delivery => 'Delivery',
        ServiceType.pickup => 'Pickup',
        ServiceType.freight => 'Freight',
        ServiceType.storage => 'Storage',
        ServiceType.bike => 'Bike courier',
      };
}

/// One step in the shipment journey.
class ShipmentEvent extends Equatable {
  const ShipmentEvent({
    required this.title,
    required this.description,
    required this.time,
    this.done = true,
  });

  final String title;
  final String description;
  final DateTime time;
  final bool done;

  @override
  List<Object?> get props => [title, description, time, done];
}

/// Core domain entity — a Moviq shipment.
class Shipment extends Equatable {
  const Shipment({
    required this.id,
    required this.trackingNumber,
    required this.serviceType,
    required this.status,
    required this.origin,
    required this.destination,
    required this.recipientName,
    required this.recipientPhone,
    required this.weightKg,
    required this.price,
    required this.createdAt,
    required this.estimatedDelivery,
    required this.timeline,
    this.notes = '',
    this.currentLocation = '',
  });

  final String id;
  final String trackingNumber;
  final ServiceType serviceType;
  final ShipmentStatus status;
  final String origin;
  final String destination;
  final String recipientName;
  final String recipientPhone;
  final double weightKg;
  final double price;
  final DateTime createdAt;
  final DateTime estimatedDelivery;
  final List<ShipmentEvent> timeline;
  final String notes;
  final String currentLocation;

  bool get isActive => status.isActive;

  @override
  List<Object?> get props => [
        id,
        trackingNumber,
        serviceType,
        status,
        origin,
        destination,
        recipientName,
        recipientPhone,
        weightKg,
        price,
        createdAt,
        estimatedDelivery,
        timeline,
        notes,
        currentLocation,
      ];
}
