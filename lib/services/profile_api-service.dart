import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:system_live/services/api_services.dart';

class ProfileApiService {
  ProfileApiService._();

  static final ProfileApiService instance =
  ProfileApiService._();

  static String get _baseUrl =>
      '${ApiService.baseUrl}/api/profile';

  Future<Map<String, String>> _headers() async {
    final headers = await ApiService.getAuthHeaders();

    return {
      ...headers,
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Map<String, dynamic> _decodeResponse(
      http.Response response,
      ) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message'] ?? 'Profile request failed',
      );
    }

    return decoded;
  }

  // GET MY PROFILE

  Future<Map<String, dynamic>> getMyProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/me'),
        headers: await _headers(),
      );

      final result = _decodeResponse(response);
      final data = result['data'];

      if (data is! Map) {
        throw Exception('Invalid profile data');
      }

      return Map<String, dynamic>.from(data);
    } catch (error) {
      throw Exception('Unable to load profile: $error');
    }
  }

  // CREATE / UPDATE PROFILE

  Future<Map<String, dynamic>> updateMyProfile({
    required String fullName,
    required String username,
    required String dateOfBirth,
    required String gender,
    String bio = '',
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/me'),
        headers: await _headers(),
        body: jsonEncode({
          'full_name': fullName.trim(),
          'username': username.trim().toLowerCase(),
          'date_of_birth': dateOfBirth,
          'gender': gender,
          'bio': bio.trim(),
        }),
      );

      final result = _decodeResponse(response);
      final data = result['data'];

      if (data is! Map) {
        throw Exception('Invalid profile response');
      }

      return Map<String, dynamic>.from(data);
    } catch (error) {
      throw Exception('Unable to save profile: $error');
    }
  }

  // UPLOAD PROFILE PHOTO

  Future<Map<String, dynamic>> uploadProfilePhoto(
      File imageFile,
      ) async {
    try {
      if (!await imageFile.exists()) {
        throw Exception('Selected image does not exist');
      }

      final headers = await ApiService.getAuthHeaders();

      // Multipart requests must set their own content type.
      headers.removeWhere(
            (key, value) =>
        key.toLowerCase() == 'content-type',
      );

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/photo'),
      );

      request.headers.addAll(headers);

      request.files.add(
        await http.MultipartFile.fromPath(
          'profile_image',
          imageFile.path,
        ),
      );

      final streamedResponse = await request.send();

      final response =
      await http.Response.fromStream(streamedResponse);

      final result = _decodeResponse(response);
      final data = result['data'];

      if (data is! Map) {
        throw Exception('Invalid photo upload response');
      }

      return Map<String, dynamic>.from(data);
    } catch (error) {
      throw Exception(
        'Unable to upload profile photo: $error',
      );
    }
  }
}