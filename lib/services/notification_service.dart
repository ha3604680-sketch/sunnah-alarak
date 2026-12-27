import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_service.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _localPlugin =
      FlutterLocalNotificationsPlugin();

  static const String adminTopic = 'sunnah_admin_orders';
  static const String allUsersTopic = 'sunnah_all_users';

  static Future<void> initialize() async {
    if (!FirebaseService.isInitialized) return;
    try {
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
              'أوامر سنة الأراك',
              channelDescription: 'حالة الطلب والتنبيهات الترويجية',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
            ),
            iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
          ),
        );
      });
    } catch (_) {
      // حماية تمنع إغلاق التطبيق عند تعذر تهيئة الإشعارات
    }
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
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'fcmTokens': FieldValue.arrayUnion([token]),
        }, SetOptions(merge: true));
      }
      if (isAdmin) {
        await messaging.subscribeToTopic(adminTopic);
      }
    } catch (_) {}
  }
}
