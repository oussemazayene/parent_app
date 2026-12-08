import '../../../../core/utils/json.dart';

class TrackingModel {
  final String status;
  final String driverName;
  final String car;
  final String driverPhone;
  final bool isOnline;
  final double driverLat;
  final double driverLng;
  final double pickupLat;
  final double pickupLng;
  final String pickupAddress;
  final double distanceKm;
  final int etaMinutes;
  final bool arrived;

  const TrackingModel({
    required this.status,
    required this.driverName,
    required this.car,
    required this.driverPhone,
    required this.isOnline,
    required this.driverLat,
    required this.driverLng,
    required this.pickupLat,
    required this.pickupLng,
    required this.pickupAddress,
    required this.distanceKm,
    required this.etaMinutes,
    required this.arrived,
  });

  factory TrackingModel.fromJson(Map<String, dynamic> json) {
    final driver = (json['driver'] as Map).cast<String, dynamic>();
    final location = (json['driverLocation'] as Map).cast<String, dynamic>();
    final pickup = (json['pickup'] as Map).cast<String, dynamic>();

    return TrackingModel(
      status: asString(json['status']),
      driverName: asString(driver['name']),
      car: asString(driver['car']),
      driverPhone: asString(driver['phone']),
      isOnline: driver['isOnline'] == true,
      driverLat: asDouble(location['lat']),
      driverLng: asDouble(location['lng']),
      pickupLat: asDouble(pickup['lat']),
      pickupLng: asDouble(pickup['lng']),
      pickupAddress: asString(pickup['address']),
      distanceKm: asDouble(json['distanceKm']),
      etaMinutes: asInt(json['etaMinutes']),
      arrived: json['arrived'] == true,
    );
  }
}
