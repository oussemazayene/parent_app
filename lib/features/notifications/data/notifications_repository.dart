import '../../../core/network/api_client.dart';
import 'models/notification_model.dart';

class NotificationsRepository {
  final ApiClient _api = ApiClient.instance;

  Future<List<NotificationModel>> getNotifications() async {
    final data = await _api.get('/notifications') as List;
    return data
        .map((e) => NotificationModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<void> markAllRead() async {
    await _api.patch('/notifications/read-all');
  }
}
