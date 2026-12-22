/// Dates are kept as 'yyyy-MM-dd' strings, which is exactly what the
/// Spring Boot LocalDate fields send and expect.
class ServiceRecord {
  final int? id;
  final int vehicleId;
  final String vehicleNumber; // read-only, filled by backend
  final String serviceDate;
  final String serviceType;
  final String serviceCenter;
  final double cost;
  final int odometerReading;
  final String? nextServiceDate;
  final String? remarks;

  const ServiceRecord({
    this.id,
    required this.vehicleId,
    this.vehicleNumber = '',
    required this.serviceDate,
    required this.serviceType,
    required this.serviceCenter,
    required this.cost,
    required this.odometerReading,
    this.nextServiceDate,
    this.remarks,
  });

  factory ServiceRecord.fromJson(Map<String, dynamic> json) => ServiceRecord(
        id: (json['id'] as num?)?.toInt(),
        vehicleId: (json['vehicleId'] as num?)?.toInt() ?? 0,
        vehicleNumber: json['vehicleNumber'] as String? ?? '',
        serviceDate: json['serviceDate'] as String? ?? '',
        serviceType: json['serviceType'] as String? ?? '',
        serviceCenter: json['serviceCenter'] as String? ?? '',
        cost: (json['cost'] as num?)?.toDouble() ?? 0,
        odometerReading: (json['odometerReading'] as num?)?.toInt() ?? 0,
        nextServiceDate: json['nextServiceDate'] as String?,
        remarks: json['remarks'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'vehicleId': vehicleId,
        'serviceDate': serviceDate,
        'serviceType': serviceType,
        'serviceCenter': serviceCenter,
        'cost': cost,
        'odometerReading': odometerReading,
        'nextServiceDate': nextServiceDate,
        'remarks': remarks,
      };
}
