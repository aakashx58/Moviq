import '../entities/create_shipment_params.dart';
import '../entities/shipment.dart';

/// Domain contract for shipment operations.
abstract interface class ShipmentRepository {
  Future<List<Shipment>> getShipments();

  Future<Shipment> getShipmentById(String id);

  Future<Shipment> createShipment(CreateShipmentParams params);

  Future<Shipment> cancelShipment(String id);
}
