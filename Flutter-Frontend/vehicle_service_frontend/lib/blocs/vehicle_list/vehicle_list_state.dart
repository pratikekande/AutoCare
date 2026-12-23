import 'package:equatable/equatable.dart';
import '../../models/vehicle.dart';
import '../common.dart';

class VehicleListState extends Equatable {
  const VehicleListState({
    this.status = LoadStatus.initial,
    this.vehicles = const [],
    this.query = '',
    this.page = 0,
    this.totalPages = 0,
    this.totalElements = 0,
    this.sortBy = 'id',
    this.ascending = false,
    this.error,
    this.actionError,
  });

  final LoadStatus status;
  final List<Vehicle> vehicles;
  final String query;
  final int page;
  final int totalPages;
  final int totalElements;
  final String sortBy;
  final bool ascending;

  /// Load/search failure (shown in place of the table).
  final String? error;

  /// One-off failure, e.g. delete failed (shown as a snackbar).
  final String? actionError;

  VehicleListState copyWith({
    LoadStatus? status,
    List<Vehicle>? vehicles,
    String? query,
    int? page,
    int? totalPages,
    int? totalElements,
    String? sortBy,
    bool? ascending,
    String? error,
    String? actionError,
  }) =>
      VehicleListState(
        status: status ?? this.status,
        vehicles: vehicles ?? this.vehicles,
        query: query ?? this.query,
        page: page ?? this.page,
        totalPages: totalPages ?? this.totalPages,
        totalElements: totalElements ?? this.totalElements,
        sortBy: sortBy ?? this.sortBy,
        ascending: ascending ?? this.ascending,
        error: error,
        actionError: actionError,
      );

  @override
  List<Object?> get props => [
        status,
        vehicles,
        query,
        page,
        totalPages,
        totalElements,
        sortBy,
        ascending,
        error,
        actionError,
      ];
}
