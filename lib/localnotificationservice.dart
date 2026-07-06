import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {

  static final FlutterLocalNotificationsPlugin
  notifications = FlutterLocalNotificationsPlugin();

  static Future init() async {

    const AndroidInitializationSettings android =
    AndroidInitializationSettings("@mipmap/ic_launcher");

    const InitializationSettings settings =
    InitializationSettings(android: android);

    await notifications.initialize(settings);
  }

  static Future showNotification({
    required String title,
    required String body,
  }) async {

    const AndroidNotificationDetails android =
    AndroidNotificationDetails(
      "ehotelfix_channel",
      "EHotelFix Notifications",
      importance: Importance.max,
      priority: Priority.high,
    );

    await notifications.show(
      0,
      title,
      body,
      NotificationDetails(android: android),
    );
  }
}