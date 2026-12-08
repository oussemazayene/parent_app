import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/json.dart';

class BookingModel {
  final String id;
  final String driverId;
  final String driverName;
  final String car;
  final String driverPhone;
  final double pricePerTrip;
  final String childName;
  final String pickupAddress;
  final String destination;

  /// Trip date as sent by the API, "YYYY-MM-DD".
  final String isoDate;
  final String time;

  /// Pending, Confirmed, Completed or Cancelled.
  final String status;
  final String notes;

  const BookingModel({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.car,
    required this.driverPhone,
    required this.pricePerTrip,
    required this.childName,
    required this.pickupAddress,
    required this.destination,
    required this.isoDate,
    required this.time,
    required this.status,
    required this.notes,
  });

  /// "Tomorrow", "Sat 5 Dec"...
  String get date => friendlyDate(isoDate);

  bool get canBeTracked => status == 'Confirmed';

  bool get canBeCancelled => status == 'Pending' || status == 'Confirmed';

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final driver = (json['driver'] as Map?)?.cast<String, dynamic>() ?? {};
    final child = (json['child'] as Map?)?.cast<String, dynamic>() ?? {};

    return BookingModel(
      id: asString(json['id']),
      driverId: asString(json['driverId']),
      driverName: asString(driver['name']),
      car: asString(driver['car']),
      driverPhone: asString(driver['phone']),
      pricePerTrip: asDouble(driver['pricePerTrip']),
      childName: asString(child['name']),
      pickupAddress: asString(json['pickupAddress']),
      destination: asString(json['destination']),
      isoDate: asString(json['date']),
      time: asString(json['time']),
      status: asString(json['status']),
      notes: asString(json['notes']),
    );
  }
}
