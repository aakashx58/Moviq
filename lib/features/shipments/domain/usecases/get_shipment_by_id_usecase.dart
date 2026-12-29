import '../entities/shipment.dart';
import '../repositories/shipment_repository.dart';

class GetShipmentByIdUseCase {
  const GetShipmentByIdUseCase(this._repository);

  final ShipmentRepository _repository;

  Future<Shipment> call(String id) => _repository.getShipmentById(id);
}
