// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: android);
    await _notifications.initialize(settings);
  }

  static Future<void> showOrderReadyNotification() async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'order_channel',
      'Pesanan Siap',
      importance: Importance.high,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: android);
    await _notifications.show(0, 'Pesanan Siap!', 'Makanan Anda sudah bisa diambil.', details);
  }
}