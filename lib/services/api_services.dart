import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // SERVER CONFIGURATION
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.7:5000',
  );

  static const Duration requestTimeout = Duration(seconds: 20);

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  // OFFLINE DEMO CONFIGURATION
  static const String offlineDemoOtp = '123456';

  // SEND OTP
  static Future<Map<String, dynamic>> sendOtp({
    required String phone,
  }) async {
    final response = await http
        .post(
      Uri.parse('$baseUrl/api/auth/send-otp'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
      }),
    )
        .timeout(requestTimeout);

    return _handleResponse(response);
  }

  // VERIFY OTP
  static Future<Map<String, dynamic>> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await http
        .post(
      Uri.parse('$baseUrl/api/auth/verify-otp'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'phone': phone,
        'otp': otp,
      }),
    )
        .timeout(requestTimeout);

    final data = _handleResponse(response);

    // SAVE JWT TOKEN
    final token = data['token'];

    if (token is! String || token.isEmpty) {
      throw Exception(
        'Server did not return an authentication token',
      );
    }

    await storage.write(
      key: 'auth_token',
      value: token,
    );

    // SAVE USER ID
    final user = data['user'];

    if (user is Map) {
      final userId = user['id'];

      if (userId != null) {
        await storage.write(
          key: 'user_id',
          value: userId.toString(),
        );
      }
    }

    return data;
  }

  // GET HOME DATA
  static Future<Map<String, dynamic>> getHome() async {
    final response = await http
        .get(
      Uri.parse('$baseUrl/api/home'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    )
        .timeout(requestTimeout);

    return _handleResponse(response);
  }

  // GET AUTHENTICATION TOKEN
  static Future<String?> getToken() async {
    return storage.read(key: 'auth_token');
  }

  // GET CURRENT USER ID
  static Future<String?> getCurrentUserId() async {
    return storage.read(key: 'user_id');
  }

  // AUTHENTICATED REQUEST HEADERS
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // CLEAR LOGIN DATA
  static Future<void> clearToken() async {
    await storage.delete(key: 'auth_token');
    await storage.delete(key: 'user_id');
  }

  // CHECK SERVER CONNECTION
  static Future<Map<String, dynamic>> checkServer() async {
    final response = await http
        .get(
      Uri.parse('$baseUrl/api/health'),
      headers: {
        'Accept': 'application/json',
      },
    )
        .timeout(requestTimeout);

    return _handleResponse(response);
  }

  // COMMON RESPONSE HANDLER
  static Map<String, dynamic> _handleResponse(
      http.Response response,
      ) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid server response. HTTP ${response.statusCode}',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response format');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ??
            'Request failed. HTTP ${response.statusCode}',
      );
    }

    return decoded;
  }
}
