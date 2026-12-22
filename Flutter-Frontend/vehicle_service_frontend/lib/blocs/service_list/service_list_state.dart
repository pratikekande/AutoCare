import 'package:equatable/equatable.dart';
import '../../models/service_record.dart';
import '../common.dart';

class ServiceListState extends Equatable {
  const ServiceListState({
    this.status = LoadStatus.initial,
    this.services = const [],
    this.error,
    this.actionError,
  });

  final LoadStatus status;
  final List<ServiceRecord> services;
  final String? error;
  final String? actionError;

  ServiceListState copyWith({
    LoadStatus? status,
    List<ServiceRecord>? services,
    String? error,
    String? actionError,
  }) =>
      ServiceListState(
        status: status ?? this.status,
        services: services ?? this.services,
        error: error,
        actionError: actionError,
      );

  @override
  List<Object?> get props => [status, services, error, actionError];
}
