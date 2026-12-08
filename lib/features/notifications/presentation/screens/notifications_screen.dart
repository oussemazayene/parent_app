import 'package:flutter/material.dart';
import 'package:parent_app/core/utils/date_format.dart';
import 'package:parent_app/core/widgets/async_view.dart';
import 'package:parent_app/features/notifications/data/models/notification_model.dart';
import 'package:parent_app/features/notifications/data/notifications_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final notificationsRepository = NotificationsRepository();

  late Future<List<NotificationModel>> notificationsFuture;

  @override
  void initState() {
    super.initState();
    notificationsFuture = load();
  }

  /// Loads the list, then marks everything as read on the server.
  Future<List<NotificationModel>> load() async {
    final list = await notificationsRepository.getNotifications();
    if (list.any((n) => !n.read)) {
      notificationsRepository.markAllRead().catchError((_) {});
    }
    return list;
  }

  static IconData iconFor(String type) {
    switch (type) {
      case 'booking_confirmed':
        return Icons.check_circle;
      case 'booking_cancelled':
        return Icons.cancel;
      case 'driver_arriving':
        return Icons.directions_car;
      case 'booking_created':
        return Icons.send;
      default:
        return Icons.notifications;
    }
  }

  static Color colorFor(String type) {
    switch (type) {
      case 'booking_confirmed':
        return Colors.green;
      case 'booking_cancelled':
        return Colors.red;
      case 'driver_arriving':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xffF8F3ED),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Notifications",
          style: TextStyle(
            color: Color(0xff6F5848),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: FutureBuilder<List<NotificationModel>>(
        future: notificationsFuture,
        builder: (context, snapshot) => AsyncView<List<NotificationModel>>(
          snapshot: snapshot,
          onRetry: () => setState(() {
            notificationsFuture = load();
          }),
          builder: (notifications) => notifications.isEmpty
              ? const Center(
                  child: Text(
                    "No notifications yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final item = notifications[index];
          final color = colorFor(item.type);

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      color.withAlpha(40),
                  child: Icon(
                    iconFor(item.type),
                    color: color,
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: item.read ? FontWeight.w500 : FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        item.message,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  timeAgo(item.createdAt),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
        ),
      ),
    );
  }
}
