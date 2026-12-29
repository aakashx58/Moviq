import '../entities/create_shipment_params.dart';
import '../entities/shipment.dart';
import '../repositories/shipment_repository.dart';

class CreateShipmentUseCase {
  const CreateShipmentUseCase(this._repository);

  final ShipmentRepository _repository;

  Future<Shipment> call(CreateShipmentParams params) =>
      _repository.createShipment(params);
}
