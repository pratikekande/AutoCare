import 'package:equatable/equatable.dart';
import '../../models/service_record.dart';
import '../common.dart';

class ServiceListState extends Equatable {
  const ServiceListState({
    this.status = LoadStatus.initial,
    this.services = const [],
    this.page = 0,
    this.totalPages = 0,
    this.totalElements = 0,
    this.sortBy = 'serviceDate',
    this.ascending = false,
    this.error,
    this.actionError,
  });

  final LoadStatus status;
  final List<ServiceRecord> services;
  final int page;
  final int totalPages;
  final int totalElements;
  final String sortBy;
  final bool ascending;
  final String? error;
  final String? actionError;

  ServiceListState copyWith({
    LoadStatus? status,
    List<ServiceRecord>? services,
    int? page,
    int? totalPages,
    int? totalElements,
    String? sortBy,
    bool? ascending,
    String? error,
    String? actionError,
  }) =>
      ServiceListState(
        status: status ?? this.status,
        services: services ?? this.services,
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
        services,
        page,
        totalPages,
        totalElements,
        sortBy,
        ascending,
        error,
        actionError,
      ];
}
