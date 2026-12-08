import '../../../../core/utils/json.dart';

class DriverModel {
  final String id;
  final String name;
  final String car;
  final String city;
  final String phone;
  final double pricePerTrip;
  final double ratingValue;
  final int reviewsCount;
  final String availableFrom;
  final String availableTo;
  final bool isOnline;
  final double latitude;
  final double longitude;

  const DriverModel({
    required this.id,
    required this.name,
    required this.car,
    required this.city,
    required this.phone,
    required this.pricePerTrip,
    required this.ratingValue,
    required this.reviewsCount,
    required this.availableFrom,
    required this.availableTo,
    required this.isOnline,
    required this.latitude,
    required this.longitude,
  });

  /// "20 DT / Trip"
  String get price {
    final amount = pricePerTrip == pricePerTrip.roundToDouble()
        ? pricePerTrip.toStringAsFixed(0)
        : pricePerTrip.toStringAsFixed(2);
    return '$amount DT / Trip';
  }

  /// "4.9"
  String get rating => ratingValue.toStringAsFixed(1);

  /// "07:30 - 16:00"
  String get availableTime => '$availableFrom - $availableTo';

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: asString(json['id']),
      name: asString(json['name']),
      car: asString(json['car']),
      city: asString(json['city']),
      phone: asString(json['phone']),
      pricePerTrip: asDouble(json['pricePerTrip']),
      ratingValue: asDouble(json['rating']),
      reviewsCount: asInt(json['reviewsCount']),
      availableFrom: asString(json['availableFrom']),
      availableTo: asString(json['availableTo']),
      isOnline: json['isOnline'] == true,
      latitude: asDouble(json['latitude']),
      longitude: asDouble(json['longitude']),
    );
  }
}
