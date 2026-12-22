import 'package:equatable/equatable.dart';
import '../../models/vehicle.dart';
import '../common.dart';

class VehicleListState extends Equatable {
  const VehicleListState({
    this.status = LoadStatus.initial,
    this.vehicles = const [],
    this.query = '',
    this.error,
    this.actionError,
  });

  final LoadStatus status;
  final List<Vehicle> vehicles;
  final String query;

  /// Load/search failure (shown in place of the table).
  final String? error;

  /// One-off failure, e.g. delete failed (shown as a snackbar).
  final String? actionError;

  VehicleListState copyWith({
    LoadStatus? status,
    List<Vehicle>? vehicles,
    String? query,
    String? error,
    String? actionError,
  }) =>
      VehicleListState(
        status: status ?? this.status,
        vehicles: vehicles ?? this.vehicles,
        query: query ?? this.query,
        error: error,
        actionError: actionError,
      );

  @override
  List<Object?> get props => [status, vehicles, query, error, actionError];
}
