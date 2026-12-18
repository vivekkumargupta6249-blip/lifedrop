import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin
  _localNotifications = FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel =
  AndroidNotificationChannel(
    'lifedrop_channel',
    'LifeDrop Notifications',
    description: 'Emergency blood request notifications',
    importance: Importance.high,
  );

  static Future<void> initialize() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
    InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(settings);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    FirebaseMessaging.onMessage.listen(showNotification);

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint(
          "Notification opened: ${message.notification?.title}");
    });

    FirebaseMessaging.instance
        .getInitialMessage()
        .then((message) {
      if (message != null) {
        debugPrint(
            "App opened from notification.");
      }
    });
  }

  static Future<void> showNotification(
      RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) return;

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
      ),
    );
  }

  static Future<String?> getDeviceToken() async {
    return FirebaseMessaging.instance.getToken();
  }

  static Future<void> subscribeToBloodGroup(
      String bloodGroup) async {
    final topic =
    bloodGroup.replaceAll('+', 'plus').replaceAll('-', 'minus');

    await FirebaseMessaging.instance.subscribeToTopic(topic);
  }

  static Future<void> unsubscribeFromBloodGroup(
      String bloodGroup) async {
    final topic =
    bloodGroup.replaceAll('+', 'plus').replaceAll('-', 'minus');

    await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
  }
}