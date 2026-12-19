import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  // Change this to your PC's actual IPv4 address.
  static const String baseUrl = 'http://192.168.1.7:5000';

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  static Future<Map<String, dynamic>> sendOtp({
    required String phone,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/send-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phone': phone}),
    ).timeout(const Duration(seconds: 15));

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'phone': phone,
        'otp': otp,
      }),
    ).timeout(const Duration(seconds: 15));

    final data = _handleResponse(response);

    final token = data['token'];
    if (token is! String || token.isEmpty) {
      throw Exception('Server did not return an authentication token');
    }

    await storage.write(key: 'auth_token', value: token);

    return data;
  }

  static Future<void> clearToken() async {
    await storage.delete(key: 'auth_token');
  }

  static Map<String, dynamic> _handleResponse(
      http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message'] ?? 'Request failed',
      );
    }

    return decoded;
  }
}