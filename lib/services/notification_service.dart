import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_service.dart';

/// Handles Firebase Cloud Messaging (FCM) tokens, topic subscriptions,
/// and foreground audible alerts for customers and admin app.
class NotificationService {
  NotificationService._();

  static final FlutterLocalNotificationsPlugin _localPlugin =
      FlutterLocalNotificationsPlugin();

  static const String adminTopic = 'sunnah_admin_orders';
  static const String allUsersTopic = 'sunnah_all_users';

  static Future<void> initialize() async {
    if (!FirebaseService.isInitialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _localPlugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );

    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Subscribe all devices to broadcast promotions topic.
    await messaging.subscribeToTopic(allUsersTopic);

    FirebaseMessaging.onMessage.listen((message) {
      final notif = message.notification;
      if (notif == null) return;
      _localPlugin.show(
        notif.hashCode,
        notif.title,
        notif.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'sunnah_orders_channel',
            'Sunnah Al-Arak Orders',
            channelDescription: 'Order status and promotional alerts',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(presentSound: true, presentAlert: true),
        ),
      );
    });
  }

  static Future<void> syncUserToken({
    required String uid,
    required bool isAdmin,
  }) async {
    if (!FirebaseService.isInitialized) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set(
          {
            'fcmTokens': FieldValue.arrayUnion([token]),
          },
          SetOptions(merge: true),
        );
      }
      if (isAdmin) {
        await messaging.subscribeToTopic(adminTopic);
      }
    } catch (_) {
      // Non-fatal on simulators/devices without push entitlement
    }
  }
}
