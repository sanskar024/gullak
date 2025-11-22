import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// 🚀 MUST CALL IN main() BEFORE runApp()
  static Future<void> initializeNotification() async {
    // 🔐 Ask Notification Permission (Android 13 + iOS)
    await _fcm.requestPermission();

    // 🚀 ALWAYS fetch + save FCM token (Not only on login)
    await _saveDeviceToken();

    // 🔄 Listen when token changes after reinstall or update
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      _saveDeviceToken(newToken);
    });

    // 🔔 Local notification init
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initializationSettings);

    // 📌 Attach listeners
    _listenForegroundMessages();
    _listenBackgroundMessages();
    _listenTerminatedMessages();
  }

  // 📌 🔥 Get & save token always (login NOT needed)
  static Future<void> _saveDeviceToken([String? token]) async {
    String? finalToken = token ?? await _fcm.getToken();
    if (finalToken == null) return;

    print("🔐 DEVICE FCM Token: $finalToken");

    // final userId=FirebaseAuth.instance.currentUser!.uid;

    // if(userId.isEmpty)return;

    // // TODO: Save this token to your backend or Firestore
    // // Example Firestore:
    // FirebaseFirestore.instance.collection("users").doc(userId).update({
    //   "fcmToken": finalToken,
    // });
  }

  /// 1️⃣ Foreground messages → Show banner notification
  static void _listenForegroundMessages() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("📥 Foreground: ${message.notification?.title}");

      _showLocalNotification(
        message.notification?.title ?? "Notification",
        message.notification?.body ?? "",
      );
    });
  }

  /// 2️⃣ Background → User taps notification
  static void _listenBackgroundMessages() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📨 Background tapped: ${message.notification?.title}");

      // TODO: Navigate Here
      // navigatorKey.currentState?.pushNamed("/notificationPage");
    });
  }

  /// 3️⃣ Terminated → App opened from killed state via notification
  static Future<void> _listenTerminatedMessages() async {
    RemoteMessage? message = await _fcm.getInitialMessage();
    if (message != null) {
      print("🚪 Terminated opened: ${message.notification?.title}");

      // TODO: Navigate Here
      // navigatorKey.currentState?.pushNamed("/notificationPage");
    }
  }

  /// 🔔 Local Popup Notification
  static Future<void> _showLocalNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      "high_importance_channel",
      "High Importance Notifications",
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      notificationDetails,
    );
  }
}
