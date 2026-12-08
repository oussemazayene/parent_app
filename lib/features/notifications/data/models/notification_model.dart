import '../../../../core/utils/json.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;

  /// booking_confirmed, booking_created, booking_cancelled, driver_arriving, reminder
  final String type;
  final bool read;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: asString(json['id']),
      title: asString(json['title']),
      message: asString(json['message']),
      type: asString(json['type']),
      read: json['read'] == true,
      createdAt:
          DateTime.tryParse(asString(json['createdAt']))?.toLocal() ??
              DateTime.now(),
    );
  }
}
