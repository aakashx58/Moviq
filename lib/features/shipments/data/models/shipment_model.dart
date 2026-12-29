import '../../domain/entities/shipment.dart';

/// Data-layer representation of a shipment. JSON-ready; maps to [Shipment].
class ShipmentModel {
  const ShipmentModel({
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

  factory ShipmentModel.fromJson(Map<String, dynamic> json) {
    return ShipmentModel(
      id: json['id'] as String,
      trackingNumber: json['trackingNumber'] as String,
      serviceType: json['serviceType'] as String,
      status: json['status'] as String,
      origin: json['origin'] as String,
      destination: json['destination'] as String,
      recipientName: json['recipientName'] as String,
      recipientPhone: json['recipientPhone'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      estimatedDelivery: DateTime.parse(json['estimatedDelivery'] as String),
      timeline: (json['timeline'] as List<dynamic>? ?? const [])
          .map((event) => Map<String, dynamic>.from(event as Map))
          .toList(),
      notes: json['notes'] as String? ?? '',
      currentLocation: json['currentLocation'] as String? ?? '',
    );
  }

  final String id;
  final String trackingNumber;
  final String serviceType;
  final String status;
  final String origin;
  final String destination;
  final String recipientName;
  final String recipientPhone;
  final double weightKg;
  final double price;
  final DateTime createdAt;
  final DateTime estimatedDelivery;
  final List<Map<String, dynamic>> timeline;
  final String notes;
  final String currentLocation;

  Map<String, dynamic> toJson() => {
        'id': id,
        'trackingNumber': trackingNumber,
        'serviceType': serviceType,
        'status': status,
        'origin': origin,
        'destination': destination,
        'recipientName': recipientName,
        'recipientPhone': recipientPhone,
        'weightKg': weightKg,
        'price': price,
        'createdAt': createdAt.toIso8601String(),
        'estimatedDelivery': estimatedDelivery.toIso8601String(),
        'timeline': timeline,
        'notes': notes,
        'currentLocation': currentLocation,
      };

  Shipment toEntity() {
    return Shipment(
      id: id,
      trackingNumber: trackingNumber,
      serviceType: ServiceType.values.byName(serviceType),
      status: ShipmentStatus.values.byName(status),
      origin: origin,
      destination: destination,
      recipientName: recipientName,
      recipientPhone: recipientPhone,
      weightKg: weightKg,
      price: price,
      createdAt: createdAt,
      estimatedDelivery: estimatedDelivery,
      timeline: timeline.map((event) {
        return ShipmentEvent(
          title: event['title'] as String? ?? 'Update',
          description: event['description'] as String? ?? '',
          time: DateTime.parse(event['time'] as String),
          done: event['done'] as bool? ?? false,
        );
      }).toList(),
      notes: notes,
      currentLocation: currentLocation,
    );
  }
}
