import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:system_live/services/api_services.dart';

class ChatApiService {
  static const Duration timeout = Duration(seconds: 20);

  static Uri _uri(String path) {
    return Uri.parse('${ApiService.baseUrl}/api/chat$path');
  }

  static Future<Map<String, String>> _headers() async {
    final headers = await ApiService.getAuthHeaders();

    if (!headers.containsKey('Authorization')) {
      throw Exception(
        'Please log in before using Chat.',
      );
    }

    return headers;
  }

  static Map<String, dynamic> _decodeResponse(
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
      throw Exception('Invalid Chat response format.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ??
            'Chat request failed: HTTP ${response.statusCode}',
      );
    }

    return decoded;
  }

  static Map<String, dynamic> _map(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return <String, dynamic>{};
  }

  static List<Map<String, dynamic>> _list(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // ==========================================
  // GET CONVERSATIONS
  // GET /api/chat/conversations
  // ==========================================

  static Future<List<Map<String, dynamic>>>
  getConversations() async {
    final response = await http
        .get(
      _uri('/conversations'),
      headers: await _headers(),
    )
        .timeout(timeout);

    final result = _decodeResponse(response);

    return _list(result['data']);
  }

  // ==========================================
  // CREATE OR OPEN DIRECT CONVERSATION
  // POST /api/chat/conversations
  // ==========================================

  static Future<Map<String, dynamic>> createConversation({
    required int userId,
  }) async {
    if (userId <= 0) {
      throw Exception('Invalid recipient user ID.');
    }

    final response = await http
        .post(
      _uri('/conversations'),
      headers: await _headers(),
      body: jsonEncode({
        'userId': userId,
      }),
    )
        .timeout(timeout);

    final result = _decodeResponse(response);

    return _map(result['data']);
  }

  // ==========================================
  // GET MESSAGE HISTORY
  // GET /api/chat/conversations/:id/messages
  // ==========================================

  static Future<List<Map<String, dynamic>>> getMessages({
    required int conversationId,
    int limit = 50,
    int? beforeId,
  }) async {
    if (conversationId <= 0) {
      throw Exception('Invalid conversation ID.');
    }

    final queryParameters = <String, String>{
      'limit': limit.clamp(1, 100).toString(),
      if (beforeId != null) 'beforeId': beforeId.toString(),
    };

    final uri = _uri(
      '/conversations/$conversationId/messages',
    ).replace(queryParameters: queryParameters);

    final response = await http
        .get(
      uri,
      headers: await _headers(),
    )
        .timeout(timeout);

    final result = _decodeResponse(response);

    return _list(result['data']);
  }

  // ==========================================
  // SEND TEXT MESSAGE
  // POST /api/chat/conversations/:id/messages
  // ==========================================

  static Future<Map<String, dynamic>> sendMessage({
    required int conversationId,
    required String messageText,
  }) async {
    if (conversationId <= 0) {
      throw Exception('Invalid conversation ID.');
    }

    final message = messageText.trim();

    if (message.isEmpty) {
      throw Exception('Message cannot be empty.');
    }

    if (message.length > 5000) {
      throw Exception(
        'Message cannot exceed 5000 characters.',
      );
    }

    final response = await http
        .post(
      _uri('/conversations/$conversationId/messages'),
      headers: await _headers(),
      body: jsonEncode({
        'messageText': message,
      }),
    )
        .timeout(timeout);

    final result = _decodeResponse(response);

    return _map(result['data']);
  }

  // ==========================================
  // MARK CONVERSATION AS READ
  // PUT /api/chat/conversations/:id/read
  // ==========================================

  static Future<bool> markAsRead({
    required int conversationId,
  }) async {
    if (conversationId <= 0) {
      throw Exception('Invalid conversation ID.');
    }

    final response = await http
        .put(
      _uri('/conversations/$conversationId/read'),
      headers: await _headers(),
    )
        .timeout(timeout);

    final result = _decodeResponse(response);

    return result['success'] == true;
  }
}