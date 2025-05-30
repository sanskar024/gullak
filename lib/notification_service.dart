

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'default_channel_id',
      'Default Channel',
      channelDescription: 'Used for basic notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      title,
      body,
      notificationDetails,
    );
  }
}


// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class NotificationService {
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   Future<void> init() async {
//     // Request Notification Permissions
//     NotificationSettings settings = await _firebaseMessaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       print('User granted notification permissions');

//       // Configure Firebase Messaging
//       FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//         print('Foreground message received');
//         _showNotification(message);
//       });

//       // Handle background messages
//       FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//         print('A new onMessageOpenedApp event was published');
//         _handleMessage(message);
//       });

//       // Initialize local notifications
//       const AndroidInitializationSettings initializationSettingsAndroid =
//           AndroidInitializationSettings('@mipmap/ic_launcher');

//       final InitializationSettings initializationSettings =
//           InitializationSettings(android: initializationSettingsAndroid);

//       await _flutterLocalNotificationsPlugin.initialize(
//         initializationSettings,
//         onDidReceiveNotificationResponse: _onNotificationTap,
//       );

//       // Get FCM Token
//       String? token = await _firebaseMessaging.getToken();
//       print('FCM Token: $token');
//     }
//   }

//   Future<void> _showNotification(RemoteMessage message) async {
//     AndroidNotificationDetails androidPlatformChannelSpecifics =
//         AndroidNotificationDetails(
//           'hello_store_channel',
//           'Hello Store Notifications',
//           importance: Importance.max,
//           priority: Priority.high,
//         );

//     NotificationDetails platformChannelSpecifics = NotificationDetails(
//       android: androidPlatformChannelSpecifics,
//     );

//     await _flutterLocalNotificationsPlugin.show(
//       DateTime.now().millisecondsSinceEpoch.remainder(100000),
//       message.notification?.title,
//       message.notification?.body,
//       platformChannelSpecifics,
//     );
//   }

//   void _handleMessage(RemoteMessage message) {
//     // Handle notification tap when app is in background
//     print('Notification tapped: ${message.data}');
//     // Optionally navigate to a specific screen based on the message
//   }

//   void _onNotificationTap(NotificationResponse details) {
//     // Handle notification tap when app is closed or in foreground
//     print('Notification tapped');
//   }

//   // Method to send a local notification
//   Future<void> sendLocalNotification({
//     required String title,
//     required String body,
//   }) async {
//     AndroidNotificationDetails androidPlatformChannelSpecifics =
//         AndroidNotificationDetails(
//           'hello_store_channel',
//           'Hello Store Notifications',
//           importance: Importance.max,
//           priority: Priority.high,
//         );

//     NotificationDetails platformChannelSpecifics = NotificationDetails(
//       android: androidPlatformChannelSpecifics,
//     );

//     await _flutterLocalNotificationsPlugin.show(
//       DateTime.now().millisecondsSinceEpoch.remainder(100000),
//       title,
//       body,
//       platformChannelSpecifics,
//     );
//   }
// }
