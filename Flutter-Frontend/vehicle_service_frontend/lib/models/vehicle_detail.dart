import 'service_record.dart';
import 'vehicle.dart';

class VehicleDetail {
  final Vehicle vehicle;
  final List<ServiceRecord> services;
  final int serviceCount;
  final double totalSpent;

  const VehicleDetail({
    required this.vehicle,
    required this.services,
    required this.serviceCount,
    required this.totalSpent,
  });

  factory VehicleDetail.fromJson(Map<String, dynamic> json) => VehicleDetail(
        vehicle: Vehicle.fromJson(json['vehicle'] as Map<String, dynamic>),
        services: ((json['services'] as List?) ?? [])
            .map((e) => ServiceRecord.fromJson(e as Map<String, dynamic>))
            .toList(),
        serviceCount: (json['serviceCount'] as num?)?.toInt() ?? 0,
        totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0,
      );
}