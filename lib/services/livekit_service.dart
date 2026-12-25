import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';

class LiveKitService {
  // Your computer's local IP address.
  static const String baseUrl = 'http://192.168.1.7:5000';

  Room? _room;

  Room? get room => _room;

  bool get isConnected => _room != null;

  Future<void> connect({
    required String roomName,
    required String participantName,
    required bool isHost,
  }) async {
    try {
      // Request a LiveKit token from Node.js.
      final response = await http
          .post(
        Uri.parse('$baseUrl/api/livekit/token'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'roomName': roomName,
          'participantName': participantName,
        }),
      )
          .timeout(const Duration(seconds: 20));

      final result = jsonDecode(response.body);

      if (response.statusCode != 200 || result['success'] != true) {
        throw Exception(
          result['message'] ?? 'Unable to generate LiveKit token',
        );
      }

      final data = result['data'];

      if (data == null ||
          data['token'] == null ||
          data['serverUrl'] == null) {
        throw Exception('Invalid LiveKit response from backend');
      }

      final String token = data['token'];
      final String serverUrl = data['serverUrl'];

      // Disconnect any previous room first.
      await disconnect();

      _room = Room();

      // Connect to LiveKit Cloud.
      await _room!.connect(
        serverUrl,
        token,
      );

      // Enable camera and microphone for the host.
      if (isHost) {
        await _room!.localParticipant?.setCameraEnabled(true);
        await _room!.localParticipant?.setMicrophoneEnabled(true);
      }
    } catch (error) {
      await disconnect();
      throw Exception('LiveKit connection failed: $error');
    }
  }

  Future<void> disconnect() async {
    final currentRoom = _room;
    _room = null;

    if (currentRoom != null) {
      await currentRoom.disconnect();
      await currentRoom.dispose();
    }
  }
}