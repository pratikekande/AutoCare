import 'package:equatable/equatable.dart';
import '../../models/dashboard_data.dart';
import '../common.dart';

class DashboardState extends Equatable {
  const DashboardState({
    this.status = LoadStatus.initial,
    this.data,
    this.error,
  });

  final LoadStatus status;
  final DashboardData? data;
  final String? error;

  DashboardState copyWith({
    LoadStatus? status,
    DashboardData? data,
    String? error,
  }) =>
      DashboardState(
        status: status ?? this.status,
        data: data ?? this.data,
        error: error,
      );

  @override
  List<Object?> get props => [status, data, error];
}
