import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';

class LiveKitService {
  // Your computer's local IP address.
  static const String baseUrl = 'http://192.168.1.7:5000';

  Room? _room;
  CameraPosition _cameraPosition = CameraPosition.front;

  Room? get room => _room;

  bool get isConnected => _room != null;

  LocalVideoTrack? get localVideoTrack {
    final publications =
        _room?.localParticipant?.videoTrackPublications;

    if (publications == null) return null;

    for (final publication in publications) {
      final track = publication.track;

      if (track is LocalVideoTrack) {
        return track;
      }
    }

    return null;
  }

  Future<void> connect({
    required String roomName,
    required String participantName,
    required bool isHost,
  }) async {
    try {
      await disconnect();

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

      if (response.statusCode != 200 ||
          result['success'] != true) {
        throw Exception(
          result['message'] ?? 'Unable to generate LiveKit token',
        );
      }

      final data = result['data'];

      if (data == null ||
          data['token'] == null ||
          data['serverUrl'] == null) {
        throw Exception('Invalid LiveKit response');
      }

      final String token = data['token'];
      final String serverUrl = data['serverUrl'];

      final newRoom = Room();
      _room = newRoom;

      await newRoom.connect(serverUrl, token);

      if (isHost) {
        await newRoom.localParticipant?.setCameraEnabled(true);
        await newRoom.localParticipant?.setMicrophoneEnabled(true);
      }

      _cameraPosition = CameraPosition.front;
    } catch (error) {
      await disconnect();
      throw Exception('LiveKit connection failed: $error');
    }
  }

  // Switch between front and rear cameras.
  Future<void> switchCamera() async {
    if (kIsWeb) {
      throw Exception(
        'Use the browser camera controls on Web.',
      );
    }

    final track = localVideoTrack;

    if (track == null) {
      throw Exception(
        'Camera is not active. Start the live stream first.',
      );
    }

    final previousPosition = _cameraPosition;

    final nextPosition =
    previousPosition == CameraPosition.front
        ? CameraPosition.back
        : CameraPosition.front;

    try {
      await track.setCameraPosition(nextPosition);
      _cameraPosition = nextPosition;
    } catch (error) {
      _cameraPosition = previousPosition;
      throw Exception('Unable to switch camera: $error');
    }
  }

  Future<void> setMicrophoneEnabled(bool enabled) async {
    final participant = _room?.localParticipant;

    if (participant == null) {
      throw Exception('Not connected to a live room');
    }

    await participant.setMicrophoneEnabled(enabled);
  }

  Future<void> setCameraEnabled(bool enabled) async {
    final participant = _room?.localParticipant;

    if (participant == null) {
      throw Exception('Not connected to a live room');
    }

    await participant.setCameraEnabled(enabled);
  }

  Future<void> disconnect() async {
    final currentRoom = _room;
    _room = null;

    if (currentRoom != null) {
      await currentRoom.disconnect();
      await currentRoom.dispose();
    }

    _cameraPosition = CameraPosition.front;
  }
}