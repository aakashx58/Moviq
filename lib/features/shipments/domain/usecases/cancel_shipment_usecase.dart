import '../entities/shipment.dart';
import '../repositories/shipment_repository.dart';

class CancelShipmentUseCase {
  const CancelShipmentUseCase(this._repository);

  final ShipmentRepository _repository;

  Future<Shipment> call(String id) => _repository.cancelShipment(id);
}
