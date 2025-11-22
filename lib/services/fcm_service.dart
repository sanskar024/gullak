import 'dart:convert';
import 'package:http/http.dart' as http;

class FCMService {
  static const String baseUrl = "http://10.0.2.2:8000"; // 👈 Android emulator to PC

  static Future<void> sendNotificationToAdmin({
    required String token,
    required String orderId,
    required String message,
  }) async {
    final url = Uri.parse("$baseUrl/send-notification");

    await http.post(
      url,
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: {
        "token": token,
        "title": "New Order #$orderId",
        "body": message,
        "order_id": orderId,
      },
    );
  }
}
