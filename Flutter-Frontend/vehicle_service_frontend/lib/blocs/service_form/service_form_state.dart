import 'package:equatable/equatable.dart';
import '../../models/service_record.dart';
import '../../models/vehicle.dart';
import '../common.dart';

class ServiceFormState extends Equatable {
  const ServiceFormState({
    this.status = FormStatus.loading,
    this.vehicles = const [],
    this.record,
    this.error,
  });

  final FormStatus status;

  /// Options for the vehicle dropdown.
  final List<Vehicle> vehicles;

  /// The record being edited (null when adding).
  final ServiceRecord? record;

  /// failure => load error. ready + error => submit error.
  final String? error;

  ServiceFormState copyWith({
    FormStatus? status,
    List<Vehicle>? vehicles,
    ServiceRecord? record,
    String? error,
  }) =>
      ServiceFormState(
        status: status ?? this.status,
        vehicles: vehicles ?? this.vehicles,
        record: record ?? this.record,
        error: error,
      );

  @override
  List<Object?> get props => [status, vehicles, record, error];
}
