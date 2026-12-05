/// NotificationService — simulates SMS sending via the backend /notifications endpoint.
/// In a real deployment, this would integrate Twilio through the FastAPI backend.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class NotificationService {
  static const String baseUrl = 'http://10.0.2.2:8000';
  final AuthService _authService = AuthService();

  Future<void> sendSms(String message) async {
    try {
      final token = await _authService.getToken();
      if (token == null) return;

      await http.post(
        Uri.parse('$baseUrl/notifications/send-sms?message=${Uri.encodeComponent(message)}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    } catch (_) {
      // Silently fail — notification is a non-critical feature
    }
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    try {
      final token = await _authService.getToken();
      if (token == null) return [];

      final response = await http.get(
        Uri.parse('$baseUrl/notifications'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
    } catch (_) {}
    return [];
  }
}
