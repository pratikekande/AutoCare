import 'package:equatable/equatable.dart';
import '../../models/vehicle.dart';
import '../common.dart';

class VehicleFormState extends Equatable {
  const VehicleFormState({
    required this.status,
    this.vehicle,
    this.error,
  });

  final FormStatus status;

  /// The vehicle being edited (null when adding).
  final Vehicle? vehicle;

  /// failure => load error. ready + error => submit error.
  final String? error;

  VehicleFormState copyWith({
    FormStatus? status,
    Vehicle? vehicle,
    String? error,
  }) =>
      VehicleFormState(
        status: status ?? this.status,
        vehicle: vehicle ?? this.vehicle,
        error: error,
      );

  @override
  List<Object?> get props => [status, vehicle, error];
}
