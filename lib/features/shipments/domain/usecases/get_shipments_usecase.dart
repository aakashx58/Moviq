import '../entities/shipment.dart';
import '../repositories/shipment_repository.dart';

class GetShipmentsUseCase {
  const GetShipmentsUseCase(this._repository);

  final ShipmentRepository _repository;

  Future<List<Shipment>> call() => _repository.getShipments();
}
