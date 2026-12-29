import 'dart:math';

import '../../../../core/errors/failures.dart';

/// Remote data source contract (raw JSON maps in, raw JSON maps out).
abstract interface class ShipmentRemoteDataSource {
  Future<List<Map<String, dynamic>>> fetchShipments();

  Future<Map<String, dynamic>> createShipment(Map<String, dynamic> payload);

  Future<Map<String, dynamic>> cancelShipment(String id);
}

/// In-memory demo source seeded with realistic Nigerian shipments.
///
/// Replace with a Dio-backed implementation when the Moviq API is ready —
/// the repository, domain and UI stay unchanged.
class ShipmentRemoteDataSourceImpl implements ShipmentRemoteDataSource {
  ShipmentRemoteDataSourceImpl() {
    _seed();
  }

  final Map<String, Map<String, dynamic>> _shipments = {};
  int _sequence = 100;

  static const Duration _latency = Duration(milliseconds: 400);

  @override
  Future<List<Map<String, dynamic>>> fetchShipments() async {
    await Future<void>.delayed(_latency);
    final list = _shipments.values.map(_copy).toList()
      ..sort(
        (a, b) => (b['createdAt'] as String).compareTo(
          a['createdAt'] as String,
        ),
      );
    return list;
  }

  @override
  Future<Map<String, dynamic>> createShipment(
    Map<String, dynamic> payload,
  ) async {
    await Future<void>.delayed(_latency);
    final now = DateTime.now();
    final id = 'mvq-${++_sequence}-${now.microsecondsSinceEpoch}';
    final serviceType = payload['serviceType'] as String? ?? 'delivery';
    final eta = now.add(_etaFor(serviceType));
    final origin = payload['origin'] as String? ?? '';
    final destination = payload['destination'] as String? ?? '';

    final shipment = <String, dynamic>{
      'id': id,
      'trackingNumber': _nextTrackingNumber(),
      'serviceType': serviceType,
      'status': 'pending',
      'origin': origin,
      'destination': destination,
      'recipientName': payload['recipientName'],
      'recipientPhone': payload['recipientPhone'],
      'weightKg': payload['weightKg'],
      'price': payload['price'],
      'createdAt': now.toIso8601String(),
      'estimatedDelivery': eta.toIso8601String(),
      'currentLocation': origin,
      'notes': payload['notes'] ?? '',
      'timeline': [
        _event(
          'Order placed',
          'We received your request',
          now,
        ),
        _event(
          'Picked up',
          'A courier collects the package',
          now.add(const Duration(minutes: 45)),
          done: false,
        ),
        _event(
          'In transit',
          'On the way from $origin to $destination',
          now.add(const Duration(hours: 2)),
          done: false,
        ),
        _event(
          'Out for delivery',
          'Courier is heading to the recipient',
          eta.subtract(const Duration(hours: 2)),
          done: false,
        ),
        _event(
          'Delivered',
          'Package handed to the recipient',
          eta,
          done: false,
        ),
      ],
    };

    _shipments[id] = shipment;
    return _copy(shipment);
  }

  @override
  Future<Map<String, dynamic>> cancelShipment(String id) async {
    await Future<void>.delayed(_latency);
    final shipment = _shipments[id];
    if (shipment == null) {
      throw const ServerFailure('We could not find that shipment.');
    }
    if (!_isActive(shipment['status'] as String)) {
      throw const ServerFailure('Only active shipments can be cancelled.');
    }

    shipment['status'] = 'cancelled';

    // Drop pending steps and append the cancellation event.
    final timeline = (shipment['timeline'] as List)
        .map((event) => Map<String, dynamic>.from(event as Map))
        .where((event) => event['done'] == true)
        .toList()
      ..add(
        _event(
          'Cancelled',
          'This shipment was cancelled',
          DateTime.now(),
        ),
      );

    shipment['timeline'] = timeline;
    return _copy(shipment);
  }

  // ---------------------------------------------------------------------------
  // Seed data
  // ---------------------------------------------------------------------------

  void _seed() {
    final now = DateTime.now();

    _put(
      id: 'seed-1',
      tracking: 'MVQ-8F2K1A',
      serviceType: 'delivery',
      status: 'inTransit',
      origin: 'Ikeja, Lagos',
      destination: 'Wuse II, Abuja',
      recipientName: 'Chinedu Okafor',
      recipientPhone: '+234 803 555 0142',
      weightKg: 2.5,
      price: 12500,
      createdAt: now.subtract(const Duration(days: 1, hours: 4)),
      eta: now.add(const Duration(hours: 20)),
      currentLocation: 'Lokoja, Kogi',
      timeline: [
        _event(
          'Order placed',
          'We received your request',
          now.subtract(const Duration(days: 1, hours: 4)),
        ),
        _event(
          'Picked up',
          'Courier collected the package in Ikeja',
          now.subtract(const Duration(days: 1)),
        ),
        _event(
          'In transit',
          'Departed Lagos hub — heading to Abuja',
          now.subtract(const Duration(hours: 9)),
        ),
        _event(
          'Out for delivery',
          'Courier will head to the recipient',
          now.add(const Duration(hours: 16)),
          done: false,
        ),
        _event(
          'Delivered',
          'Package handed to the recipient',
          now.add(const Duration(hours: 20)),
          done: false,
        ),
      ],
    );

    _put(
      id: 'seed-2',
      tracking: 'MVQ-3T9X2B',
      serviceType: 'delivery',
      status: 'outForDelivery',
      origin: 'Yaba, Lagos',
      destination: 'Lekki Phase 1, Lagos',
      recipientName: 'Amaka Nwosu',
      recipientPhone: '+234 806 555 0193',
      weightKg: 1.2,
      price: 4800,
      createdAt: now.subtract(const Duration(hours: 7)),
      eta: now.add(const Duration(hours: 2)),
      currentLocation: 'Lekki Toll Gate, Lagos',
      timeline: [
        _event(
          'Order placed',
          'We received your request',
          now.subtract(const Duration(hours: 7)),
        ),
        _event(
          'Picked up',
          'Courier collected the package in Yaba',
          now.subtract(const Duration(hours: 5)),
        ),
        _event(
          'In transit',
          'Package is moving through Lagos mainland',
          now.subtract(const Duration(hours: 3)),
        ),
        _event(
          'Out for delivery',
          'Rider is on the final leg to Lekki Phase 1',
          now.subtract(const Duration(minutes: 40)),
        ),
        _event(
          'Delivered',
          'Package handed to the recipient',
          now.add(const Duration(hours: 2)),
          done: false,
        ),
      ],
    );

    _put(
      id: 'seed-3',
      tracking: 'MVQ-6D4M7C',
      serviceType: 'pickup',
      status: 'pickedUp',
      origin: 'Victoria Island, Lagos',
      destination: 'Moviq Hub, Ikeja',
      recipientName: 'Moviq Hub',
      recipientPhone: '+234 700 668 4700',
      weightKg: 8,
      price: 6500,
      createdAt: now.subtract(const Duration(hours: 4)),
      eta: now.add(const Duration(hours: 5)),
      currentLocation: 'Victoria Island, Lagos',
      notes: 'Fragile — handle with care.',
      timeline: [
        _event(
          'Order placed',
          'We received your request',
          now.subtract(const Duration(hours: 4)),
        ),
        _event(
          'Picked up',
          'Courier is on the way to the hub',
          now.subtract(const Duration(hours: 1)),
        ),
        _event(
          'In transit',
          'Heading to Moviq Hub, Ikeja',
          now.add(const Duration(hours: 1)),
          done: false,
        ),
        _event(
          'Out for delivery',
          'Courier will head to the hub',
          now.add(const Duration(hours: 3)),
          done: false,
        ),
        _event(
          'Delivered',
          'Package checked in at the hub',
          now.add(const Duration(hours: 5)),
          done: false,
        ),
      ],
    );

    _put(
      id: 'seed-4',
      tracking: 'MVQ-1P8R5D',
      serviceType: 'delivery',
      status: 'delivered',
      origin: 'Surulere, Lagos',
      destination: 'Bodija, Ibadan',
      recipientName: 'Tunde Bakare',
      recipientPhone: '+234 805 555 0110',
      weightKg: 3.4,
      price: 9200,
      createdAt: now.subtract(const Duration(days: 4)),
      eta: now.subtract(const Duration(days: 2)),
      currentLocation: 'Bodija, Ibadan',
      timeline: [
        _event(
          'Order placed',
          'We received your request',
          now.subtract(const Duration(days: 4)),
        ),
        _event(
          'Picked up',
          'Courier collected the package in Surulere',
          now.subtract(const Duration(days: 4, hours: -2)),
        ),
        _event(
          'In transit',
          'Departed Lagos — heading to Ibadan',
          now.subtract(const Duration(days: 3)),
        ),
        _event(
          'Out for delivery',
          'Courier is heading to Bodija',
          now.subtract(const Duration(days: 2, hours: 2)),
        ),
        _event(
          'Delivered',
          'Signed for by Tunde Bakare',
          now.subtract(const Duration(days: 2)),
        ),
      ],
    );

    _put(
      id: 'seed-5',
      tracking: 'MVQ-9W3E6F',
      serviceType: 'freight',
      status: 'pending',
      origin: 'Apapa Port, Lagos',
      destination: 'Kano, Kano',
      recipientName: 'Aisha Bello',
      recipientPhone: '+234 807 555 0166',
      weightKg: 120,
      price: 85000,
      createdAt: now.subtract(const Duration(minutes: 90)),
      eta: now.add(const Duration(days: 3)),
      currentLocation: 'Apapa Port, Lagos',
      notes: 'Palletized cargo — 2 pallets. Forklift required at pickup.',
      timeline: [
        _event(
          'Order placed',
          'We received your request',
          now.subtract(const Duration(minutes: 90)),
        ),
        _event(
          'Picked up',
          'Freight team assigns a truck',
          now.add(const Duration(hours: 3)),
          done: false,
        ),
        _event(
          'In transit',
          'On the way from Apapa Port to Kano',
          now.add(const Duration(hours: 8)),
          done: false,
        ),
        _event(
          'Out for delivery',
          'Driver is heading to the recipient',
          now.add(const Duration(days: 2, hours: 12)),
          done: false,
        ),
        _event(
          'Delivered',
          'Cargo handed to the recipient',
          now.add(const Duration(days: 3)),
          done: false,
        ),
      ],
    );

    _put(
      id: 'seed-6',
      tracking: 'MVQ-5C2Y8G',
      serviceType: 'bike',
      status: 'cancelled',
      origin: 'Gbagada, Lagos',
      destination: 'Maryland, Lagos',
      recipientName: 'Ifeoma Eze',
      recipientPhone: '+234 809 555 0177',
      weightKg: 0.8,
      price: 2500,
      createdAt: now.subtract(const Duration(days: 2)),
      eta: now.subtract(const Duration(days: 2)),
      currentLocation: 'Gbagada, Lagos',
      timeline: [
        _event(
          'Order placed',
          'We received your request',
          now.subtract(const Duration(days: 2, hours: 1)),
        ),
        _event(
          'Picked up',
          'Courier collected the package in Gbagada',
          now.subtract(const Duration(days: 2, minutes: 30)),
        ),
        _event(
          'Cancelled',
          'Cancelled by the customer',
          now.subtract(const Duration(days: 2)),
        ),
      ],
    );
  }

  void _put({
    required String id,
    required String tracking,
    required String serviceType,
    required String status,
    required String origin,
    required String destination,
    required String recipientName,
    required String recipientPhone,
    required double weightKg,
    required double price,
    required DateTime createdAt,
    required DateTime eta,
    required String currentLocation,
    required List<Map<String, dynamic>> timeline,
    String notes = '',
  }) {
    _shipments[id] = {
      'id': id,
      'trackingNumber': tracking,
      'serviceType': serviceType,
      'status': status,
      'origin': origin,
      'destination': destination,
      'recipientName': recipientName,
      'recipientPhone': recipientPhone,
      'weightKg': weightKg,
      'price': price,
      'createdAt': createdAt.toIso8601String(),
      'estimatedDelivery': eta.toIso8601String(),
      'currentLocation': currentLocation,
      'notes': notes,
      'timeline': timeline,
    };
  }

  Map<String, dynamic> _event(
    String title,
    String description,
    DateTime time, {
    bool done = true,
  }) {
    return {
      'title': title,
      'description': description,
      'time': time.toIso8601String(),
      'done': done,
    };
  }

  Map<String, dynamic> _copy(Map<String, dynamic> source) {
    return {
      ...source,
      'timeline': (source['timeline'] as List)
          .map((event) => Map<String, dynamic>.from(event as Map))
          .toList(),
    };
  }

  bool _isActive(String status) =>
      status != 'delivered' && status != 'cancelled';

  Duration _etaFor(String serviceType) => switch (serviceType) {
        'bike' => const Duration(hours: 3),
        'pickup' => const Duration(hours: 8),
        'freight' => const Duration(days: 3),
        'storage' => const Duration(days: 14),
        _ => const Duration(days: 1),
      };

  String _nextTrackingNumber() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random(_sequence + DateTime.now().millisecond);
    final code = List.generate(
      6,
      (_) => alphabet[random.nextInt(alphabet.length)],
    ).join();
    return 'MVQ-$code';
  }
}
