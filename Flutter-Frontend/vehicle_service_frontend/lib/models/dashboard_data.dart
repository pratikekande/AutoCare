import 'service_record.dart';
import 'vehicle.dart';

class MonthlyRevenue {
  final String month; // 'yyyy-MM'
  final double total;

  const MonthlyRevenue({required this.month, required this.total});

  factory MonthlyRevenue.fromJson(Map<String, dynamic> json) => MonthlyRevenue(
        month: json['month'] as String? ?? '',
        total: (json['total'] as num?)?.toDouble() ?? 0,
      );
}

class ServiceTypeCount {
  final String serviceType;
  final int count;

  const ServiceTypeCount({required this.serviceType, required this.count});

  factory ServiceTypeCount.fromJson(Map<String, dynamic> json) =>
      ServiceTypeCount(
        serviceType: json['serviceType'] as String? ?? 'Other',
        count: (json['count'] as num?)?.toInt() ?? 0,
      );
}

List<T> _parseList<T>(dynamic raw, T Function(Map<String, dynamic>) fromJson) =>
    ((raw as List?) ?? [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();

class DashboardData {
  final int totalVehicles;
  final int totalServices;
  final double totalServiceCost;
  final int overdueVehicles;
  final int dueSoonVehicles;
  final List<ServiceRecord> upcomingServices;
  final List<Vehicle> attentionVehicles;
  final List<ServiceRecord> recentServices;
  final List<MonthlyRevenue> monthlyRevenue;
  final List<ServiceTypeCount> serviceTypeBreakdown;

  const DashboardData({
    required this.totalVehicles,
    required this.totalServices,
    required this.totalServiceCost,
    required this.overdueVehicles,
    required this.dueSoonVehicles,
    required this.upcomingServices,
    required this.attentionVehicles,
    required this.recentServices,
    required this.monthlyRevenue,
    required this.serviceTypeBreakdown,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) => DashboardData(
        totalVehicles: (json['totalVehicles'] as num?)?.toInt() ?? 0,
        totalServices: (json['totalServices'] as num?)?.toInt() ?? 0,
        totalServiceCost: (json['totalServiceCost'] as num?)?.toDouble() ?? 0,
        overdueVehicles: (json['overdueVehicles'] as num?)?.toInt() ?? 0,
        dueSoonVehicles: (json['dueSoonVehicles'] as num?)?.toInt() ?? 0,
        upcomingServices:
            _parseList(json['upcomingServices'], ServiceRecord.fromJson),
        attentionVehicles:
            _parseList(json['attentionVehicles'], Vehicle.fromJson),
        recentServices:
            _parseList(json['recentServices'], ServiceRecord.fromJson),
        monthlyRevenue:
            _parseList(json['monthlyRevenue'], MonthlyRevenue.fromJson),
        serviceTypeBreakdown: _parseList(
            json['serviceTypeBreakdown'], ServiceTypeCount.fromJson),
      );
}