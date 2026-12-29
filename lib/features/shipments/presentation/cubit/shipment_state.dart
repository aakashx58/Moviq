import 'package:equatable/equatable.dart';

import '../../domain/entities/shipment.dart';

enum ShipmentsFilter { all, active, delivered, cancelled }

extension ShipmentsFilterX on ShipmentsFilter {
  String get label => switch (this) {
        ShipmentsFilter.all => 'All',
        ShipmentsFilter.active => 'Active',
        ShipmentsFilter.delivered => 'Delivered',
        ShipmentsFilter.cancelled => 'Cancelled',
      };
}

class ShipmentState extends Equatable {
  const ShipmentState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.shipments = const [],
    this.filter = ShipmentsFilter.all,
    this.query = '',
    this.errorMessage,
  });

  final bool isLoading;
  final bool isSubmitting;
  final List<Shipment> shipments;
  final ShipmentsFilter filter;
  final String query;
  final String? errorMessage;

  List<Shipment> get activeShipments =>
      shipments.where((shipment) => shipment.isActive).toList();

  int get activeCount =>
      shipments.where((shipment) => shipment.isActive).length;

  int get deliveredCount => shipments
      .where((shipment) => shipment.status == ShipmentStatus.delivered)
      .length;

  int get totalCount => shipments.length;

  /// Shipments matching the active filter chip and search query.
  List<Shipment> get filteredShipments {
    final q = query.trim().toLowerCase();
    return shipments.where((shipment) {
      final matchesFilter = switch (filter) {
        ShipmentsFilter.all => true,
        ShipmentsFilter.active => shipment.isActive,
        ShipmentsFilter.delivered =>
          shipment.status == ShipmentStatus.delivered,
        ShipmentsFilter.cancelled =>
          shipment.status == ShipmentStatus.cancelled,
      };
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return shipment.trackingNumber.toLowerCase().contains(q) ||
          shipment.origin.toLowerCase().contains(q) ||
          shipment.destination.toLowerCase().contains(q) ||
          shipment.recipientName.toLowerCase().contains(q);
    }).toList();
  }

  ShipmentState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<Shipment>? shipments,
    ShipmentsFilter? filter,
    String? query,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ShipmentState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      shipments: shipments ?? this.shipments,
      filter: filter ?? this.filter,
      query: query ?? this.query,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        shipments,
        filter,
        query,
        errorMessage,
      ];
}
