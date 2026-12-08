import '../../../../core/utils/json.dart';

class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String city;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
  });

  String get firstName => fullName.trim().split(' ').first;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: asString(json['id']),
      fullName: asString(json['fullName']),
      email: asString(json['email']),
      phone: asString(json['phone']),
      address: asString(json['address']),
      city: asString(json['city']),
    );
  }
}
