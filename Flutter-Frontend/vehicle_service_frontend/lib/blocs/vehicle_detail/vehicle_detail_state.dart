import 'package:equatable/equatable.dart';
import '../../models/vehicle_detail.dart';
import '../common.dart';

class VehicleDetailState extends Equatable {
  const VehicleDetailState({
    this.status = LoadStatus.initial,
    this.detail,
    this.error,
  });

  final LoadStatus status;
  final VehicleDetail? detail;
  final String? error;

  VehicleDetailState copyWith({
    LoadStatus? status,
    VehicleDetail? detail,
    String? error,
  }) =>
      VehicleDetailState(
        status: status ?? this.status,
        detail: detail ?? this.detail,
        error: error,
      );

  @override
  List<Object?> get props => [status, detail, error];
}