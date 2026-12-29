import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/create_shipment_params.dart';
import '../../domain/entities/shipment.dart';
import '../../domain/usecases/cancel_shipment_usecase.dart';
import '../../domain/usecases/create_shipment_usecase.dart';
import '../../domain/usecases/get_shipments_usecase.dart';
import 'shipment_state.dart';

/// App-wide shipments state: list, filter, search, create and cancel.
class ShipmentCubit extends Cubit<ShipmentState> {
  ShipmentCubit(
    this._getShipments,
    this._createShipment,
    this._cancelShipment,
  ) : super(const ShipmentState());

  final GetShipmentsUseCase _getShipments;
  final CreateShipmentUseCase _createShipment;
  final CancelShipmentUseCase _cancelShipment;

  bool _hasLoadedOnce = false;

  bool get hasLoadedOnce => _hasLoadedOnce;

  Shipment? findById(String id) {
    for (final shipment in state.shipments) {
      if (shipment.id == id) return shipment;
    }
    return null;
  }

  Future<void> loadShipments({bool silent = false}) async {
    if (!silent) emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final shipments = await _getShipments();
      _hasLoadedOnce = true;
      emit(
        state.copyWith(
          isLoading: false,
          shipments: shipments,
          clearError: true,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorMessage: failure.message));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Could not load your shipments. Please try again.',
        ),
      );
    }
  }

  void setFilter(ShipmentsFilter filter) {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
  }

  void search(String query) {
    if (query == state.query) return;
    emit(state.copyWith(query: query));
  }

  /// Returns the created shipment on success, `null` on failure.
  Future<Shipment?> createShipment(CreateShipmentParams params) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final created = await _createShipment(params);
      _hasLoadedOnce = true;
      emit(
        state.copyWith(
          isSubmitting: false,
          shipments: [created, ...state.shipments],
          clearError: true,
        ),
      );
      return created;
    } on Failure catch (failure) {
      emit(state.copyWith(isSubmitting: false, errorMessage: failure.message));
      return null;
    } catch (_) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Could not create the shipment. Please try again.',
        ),
      );
      return null;
    }
  }

  Future<bool> cancelShipment(String id) async {
    if (state.isSubmitting) return false;
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      final updated = await _cancelShipment(id);
      final updatedList = [
        for (final shipment in state.shipments)
          shipment.id == id ? updated : shipment,
      ];
      emit(
        state.copyWith(
          isSubmitting: false,
          shipments: updatedList,
          clearError: true,
        ),
      );
      return true;
    } on Failure catch (failure) {
      emit(state.copyWith(isSubmitting: false, errorMessage: failure.message));
      return false;
    } catch (_) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Could not cancel the shipment. Please try again.',
        ),
      );
      return false;
    }
  }
}
