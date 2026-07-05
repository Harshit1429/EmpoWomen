import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final Logger _logger = Logger();

  Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(android: androidInit, iOS: iosInit);
    await _localNotifications.initialize(initSettings);

    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );
    _logger.i('Notification permission: ${settings.authorizationStatus}');

    FirebaseMessaging.onMessage.listen((message) {
      final notif = message.notification;
      if (notif != null) {
        showLocalNotification(title: notif.title ?? 'EmpoWer Alert', body: notif.body ?? '');
      }
    });
  }

  Future<String?> getFcmToken() => _messaging.getToken();

  Future<void> showLocalNotification({required String title, required String body, bool isUrgent = true}) async {
    final androidDetails = AndroidNotificationDetails(
      'empower_sos_channel',
      'EmpoWer Safety Alerts',
      channelDescription: 'Critical safety notifications from EmpoWer',
      importance: isUrgent ? Importance.max : Importance.defaultImportance,
      priority: isUrgent ? Priority.high : Priority.defaultPriority,
      fullScreenIntent: isUrgent,
      category: AndroidNotificationCategory.alarm,
    );
    final details = NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }
}
