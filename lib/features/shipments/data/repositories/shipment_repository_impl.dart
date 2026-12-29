import '../../../../core/errors/failures.dart';
import '../../domain/entities/create_shipment_params.dart';
import '../../domain/entities/shipment.dart';
import '../../domain/repositories/shipment_repository.dart';
import '../../domain/shipment_pricing.dart';
import '../datasources/shipment_remote_data_source.dart';
import '../models/shipment_model.dart';

class ShipmentRepositoryImpl implements ShipmentRepository {
  const ShipmentRepositoryImpl(this._remote);

  final ShipmentRemoteDataSource _remote;

  @override
  Future<List<Shipment>> getShipments() async {
    try {
      final raw = await _remote.fetchShipments();
      return raw
          .map(ShipmentModel.fromJson)
          .map((model) => model.toEntity())
          .toList();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure(
        'Could not load your shipments. Please try again.',
      );
    }
  }

  @override
  Future<Shipment> getShipmentById(String id) async {
    final shipments = await getShipments();
    for (final shipment in shipments) {
      if (shipment.id == id) return shipment;
    }
    throw const ServerFailure('We could not find that shipment.');
  }

  @override
  Future<Shipment> createShipment(CreateShipmentParams params) async {
    try {
      final payload = <String, dynamic>{
        'serviceType': params.serviceType.name,
        'origin': params.origin.trim(),
        'destination': params.destination.trim(),
        'recipientName': params.recipientName.trim(),
        'recipientPhone': params.recipientPhone.trim(),
        'weightKg': params.weightKg,
        'notes': params.notes.trim(),
        'price': ShipmentPricing.estimate(params.serviceType, params.weightKg),
      };
      final raw = await _remote.createShipment(payload);
      return ShipmentModel.fromJson(raw).toEntity();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure(
        'Could not create the shipment. Please try again.',
      );
    }
  }

  @override
  Future<Shipment> cancelShipment(String id) async {
    try {
      final raw = await _remote.cancelShipment(id);
      return ShipmentModel.fromJson(raw).toEntity();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const ServerFailure(
        'Could not cancel the shipment. Please try again.',
      );
    }
  }
}
