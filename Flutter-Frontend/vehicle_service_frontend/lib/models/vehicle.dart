import 'service_status.dart';

class Vehicle {
  final int? id;
  final String ownerName;
  final String? ownerPhone;
  final String? ownerEmail;
  final String vehicleNumber;
  final String brand;
  final String model;
  final String fuelType;
  final int? purchaseYear;

  // Read-only, calculated by the server
  final String? lastServiceDate;
  final String? nextServiceDate;
  final int? daysUntilDue;
  final ServiceStatus serviceStatus;

  const Vehicle({
    this.id,
    required this.ownerName,
    this.ownerPhone,
    this.ownerEmail,
    required this.vehicleNumber,
    required this.brand,
    required this.model,
    required this.fuelType,
    this.purchaseYear,
    this.lastServiceDate,
    this.nextServiceDate,
    this.daysUntilDue,
    this.serviceStatus = ServiceStatus.noData,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) => Vehicle(
        id: (json['id'] as num?)?.toInt(),
        ownerName: json['ownerName'] as String? ?? '',
        ownerPhone: json['ownerPhone'] as String?,
        ownerEmail: json['ownerEmail'] as String?,
        vehicleNumber: json['vehicleNumber'] as String? ?? '',
        brand: json['brand'] as String? ?? '',
        model: json['model'] as String? ?? '',
        fuelType: json['fuelType'] as String? ?? '',
        purchaseYear: (json['purchaseYear'] as num?)?.toInt(),
        lastServiceDate: json['lastServiceDate'] as String?,
        nextServiceDate: json['nextServiceDate'] as String?,
        daysUntilDue: (json['daysUntilDue'] as num?)?.toInt(),
        serviceStatus: ServiceStatus.fromApi(json['serviceStatus'] as String?),
      );

  Map<String, dynamic> toJson() => {
        'ownerName': ownerName,
        'ownerPhone':
            (ownerPhone == null || ownerPhone!.isEmpty) ? null : ownerPhone,
        'ownerEmail': ownerEmail,
        'vehicleNumber': vehicleNumber,
        'brand': brand,
        'model': model,
        'fuelType': fuelType,
        'purchaseYear': purchaseYear,
      };
}