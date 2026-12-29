import 'package:flutter_test/flutter_test.dart';
import 'package:moviq/core/errors/failures.dart';
import 'package:moviq/features/shipments/domain/entities/create_shipment_params.dart';
import 'package:moviq/features/shipments/domain/entities/shipment.dart';
import 'package:moviq/features/shipments/domain/repositories/shipment_repository.dart';
import 'package:moviq/features/shipments/domain/usecases/cancel_shipment_usecase.dart';
import 'package:moviq/features/shipments/domain/usecases/create_shipment_usecase.dart';
import 'package:moviq/features/shipments/domain/usecases/get_shipments_usecase.dart';
import 'package:moviq/features/shipments/presentation/cubit/shipment_cubit.dart';
import 'package:moviq/features/shipments/presentation/cubit/shipment_state.dart';

class _FakeShipmentRepository implements ShipmentRepository {
  _FakeShipmentRepository(this.shipments);

  List<Shipment> shipments;
  bool shouldFail = false;

  @override
  Future<List<Shipment>> getShipments() async {
    if (shouldFail) throw const ServerFailure('boom');
    return shipments;
  }

  @override
  Future<Shipment> getShipmentById(String id) async {
    return shipments.firstWhere((shipment) => shipment.id == id);
  }

  @override
  Future<Shipment> createShipment(CreateShipmentParams params) async {
    final created = _shipment(
      id: 'new',
      tracking: 'MVQ-NEW001',
      status: ShipmentStatus.pending,
      createdAt: DateTime(2026, 1, 2),
    );
    shipments = [created, ...shipments];
    return created;
  }

  @override
  Future<Shipment> cancelShipment(String id) async {
    final updated = _shipment(
      id: id,
      tracking: 'MVQ-CANCELLED',
      status: ShipmentStatus.cancelled,
    );
    shipments = [
      for (final shipment in shipments)
        shipment.id == id ? updated : shipment,
    ];
    return updated;
  }
}

Shipment _shipment({
  required String id,
  required String tracking,
  ShipmentStatus status = ShipmentStatus.inTransit,
  DateTime? createdAt,
}) {
  final time = createdAt ?? DateTime(2026, 1, 1);
  return Shipment(
    id: id,
    trackingNumber: tracking,
    serviceType: ServiceType.delivery,
    status: status,
    origin: 'Ikeja, Lagos',
    destination: 'Wuse II, Abuja',
    recipientName: 'Chinedu Okafor',
    recipientPhone: '+234 803 555 0142',
    weightKg: 2,
    price: 4200,
    createdAt: time,
    estimatedDelivery: time.add(const Duration(days: 1)),
    timeline: [
      ShipmentEvent(
        title: 'Order placed',
        description: 'We received your request',
        time: time,
      ),
    ],
  );
}

ShipmentCubit _buildCubit(_FakeShipmentRepository repository) {
  return ShipmentCubit(
    GetShipmentsUseCase(repository),
    CreateShipmentUseCase(repository),
    CancelShipmentUseCase(repository),
  );
}

void main() {
  group('ShipmentCubit', () {
    late _FakeShipmentRepository repository;
    late ShipmentCubit cubit;

    setUp(() {
      repository = _FakeShipmentRepository([
        _shipment(
          id: '1',
          tracking: 'MVQ-ACTIVE',
          status: ShipmentStatus.inTransit,
        ),
        _shipment(
          id: '2',
          tracking: 'MVQ-DONE',
          status: ShipmentStatus.delivered,
        ),
        _shipment(
          id: '3',
          tracking: 'MVQ-CANCELLED',
          status: ShipmentStatus.cancelled,
        ),
      ]);
      cubit = _buildCubit(repository);
    });

    tearDown(() => cubit.close());

    test('loads shipments and computes counters', () async {
      await cubit.loadShipments();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.shipments, hasLength(3));
      expect(cubit.state.totalCount, 3);
      expect(cubit.state.activeCount, 1);
      expect(cubit.state.deliveredCount, 1);
      expect(cubit.hasLoadedOnce, isTrue);
    });

    test('filters by status and search query', () async {
      await cubit.loadShipments();

      cubit.setFilter(ShipmentsFilter.delivered);
      expect(
        cubit.state.filteredShipments.map((shipment) => shipment.trackingNumber),
        ['MVQ-DONE'],
      );

      cubit.setFilter(ShipmentsFilter.all);
      cubit.search('abuja');
      expect(cubit.state.filteredShipments, hasLength(3));

      cubit.search('mvq-active');
      expect(cubit.state.filteredShipments.single.id, '1');
    });

    test('creates a shipment and prepends it', () async {
      await cubit.loadShipments();

      final created = await cubit.createShipment(
        const CreateShipmentParams(
          serviceType: ServiceType.delivery,
          origin: 'Ikeja, Lagos',
          destination: 'Wuse II, Abuja',
          recipientName: 'Ada Obi',
          recipientPhone: '+234 801 555 0100',
          weightKg: 2,
        ),
      );

      expect(created, isNotNull);
      expect(cubit.state.shipments.first.trackingNumber, 'MVQ-NEW001');
      expect(cubit.state.isSubmitting, isFalse);
    });

    test('cancels an active shipment in place', () async {
      await cubit.loadShipments();

      final ok = await cubit.cancelShipment('1');

      expect(ok, isTrue);
      expect(cubit.findById('1')!.status, ShipmentStatus.cancelled);
    });

    test('exposes an error message when loading fails', () async {
      repository.shouldFail = true;

      await cubit.loadShipments();

      expect(cubit.state.errorMessage, 'boom');
      expect(cubit.state.isLoading, isFalse);
    });
  });
}
