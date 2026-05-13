import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:appwrite/appwrite.dart';
import 'appwrite_client.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const AndroidInitializationSettings android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings ios = DarwinInitializationSettings();
    const InitializationSettings settings = InitializationSettings(android: android, iOS: ios);
    await _local.initialize(settings);

    try {
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      FirebaseMessaging.onMessage.listen((message) {
        _showLocalNotification(message);
      });
    } catch (e) {
      debugPrint('Firebase Messaging initialization failed: $e');
    }
  }

  static Future<void> showImmediateReminder(String title, String body, String payload) async {
    const AndroidNotificationDetails android = AndroidNotificationDetails(
      'medication_channel',
      'Medication Reminders',
      importance: Importance.high,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: android);
    await _local.show(DateTime.now().millisecondsSinceEpoch.remainder(100000), title, body, details, payload: payload);
  }

  static Future<void> _showLocalNotification(RemoteMessage message) async {
    await showImmediateReminder(
      message.notification?.title ?? 'Reminder',
      message.notification?.body ?? '',
      message.data['payload'] ?? '',
    );
  }

  static Future<void> registerFCMToken(String userId) async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      final db = AppwriteService().databases;
      final userDoc = await db.getDocument(
        databaseId: 'medminder_db',
        collectionId: 'users',
        documentId: userId,
      );
      List<dynamic> tokens = userDoc.data['fcm_tokens'] ?? [];
      if (!tokens.contains(token)) {
        tokens.add(token);
        await db.updateDocument(
          databaseId: 'medminder_db',
          collectionId: 'users',
          documentId: userId,
          data: {'fcm_tokens': tokens},
        );
      }
    }
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService.showImmediateReminder(
    message.notification?.title ?? '',
    message.notification?.body ?? '',
    '',
  );
}