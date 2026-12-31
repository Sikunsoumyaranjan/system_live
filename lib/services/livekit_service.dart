import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:livekit_client/livekit_client.dart';
import 'package:system_live/services/api_services.dart';

class LiveRoomEndedException implements Exception {
  const LiveRoomEndedException();
}

class LiveKitService {
  static const int maxCoverBytes = 160 * 1024;
  static const liveChatTopic = 'system-live-chat';
  static const liveReactionTopic = 'system-live-reaction';
  static const hostIdentity = 'host';
  static const _baseUrl = '${ApiService.baseUrl}/api/livekit';

  Room? _room;
  CameraPosition _cameraPosition = CameraPosition.front;

  Room? get room => _room;

  LocalVideoTrack? get localVideoTrack {
    final publications = _room?.localParticipant?.videoTrackPublications;
    if (publications == null) return null;

    for (final publication in publications) {
      final track = publication.track;
      if (track is LocalVideoTrack) return track;
    }
    return null;
  }

  static String coverUrl(String name) =>
      '$_baseUrl/rooms/${Uri.encodeComponent(name)}/cover';

  static Future<List<Map<String, dynamic>>> activeRooms() async {
    final response = await http
        .get(Uri.parse('$_baseUrl/rooms'))
        .timeout(ApiService.requestTimeout);
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || result['success'] != true) {
      throw const FormatException('Could not load live rooms');
    }
    return (result['data'] as List).whereType<Map<String, dynamic>>().toList();
  }

  Future<void> startBroadcast({
    required String title,
    required bool audioOnly,
    required Uint8List? cover,
    required CameraPosition cameraPosition,
    required bool microphoneEnabled,
  }) async {
    try {
      final room = await _connect({
        'role': 'host',
        'title': title,
        'audioOnly': audioOnly,
        if (cover != null) 'cover': base64Encode(cover),
      }, headers: await ApiService.getAuthHeaders());
      final participant = room.localParticipant!;
      if (!audioOnly) {
        await participant.setCameraEnabled(
          true,
          cameraCaptureOptions: CameraCaptureOptions(
            cameraPosition: cameraPosition,
          ),
        );
      }
      if (audioOnly || microphoneEnabled) {
        await participant.setMicrophoneEnabled(true);
      }
      _cameraPosition = cameraPosition;
    } catch (_) {
      await disconnect();
      rethrow;
    }
  }

  Future<Room> joinBroadcast(String roomName) async {
    try {
      return await _connect(
        {'role': 'viewer', 'roomName': roomName},
        headers: const {'Content-Type': 'application/json'},
      );
    } catch (_) {
      await disconnect();
      rethrow;
    }
  }

  Future<Room> _connect(
    Map<String, Object> request, {
    required Map<String, String> headers,
  }) async {
    await disconnect();
    final response = await http
        .post(
          Uri.parse('$_baseUrl/token'),
          headers: headers,
          body: jsonEncode(request),
        )
        .timeout(ApiService.requestTimeout);
    if (response.statusCode == 404 && request['role'] == 'viewer') {
      throw const LiveRoomEndedException();
    }
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode != 200 || result['success'] != true) {
      throw StateError(
        result['message'] as String? ?? 'Could not join the live room',
      );
    }
    final data = result['data'] as Map<String, dynamic>;
    final room = Room();
    _room = room;
    await room.connect(data['serverUrl'] as String, data['token'] as String);
    return room;
  }

  Future<CameraPosition> switchCamera() async {
    if (kIsWeb) throw StateError('Use the browser camera controls on Web');
    final track = localVideoTrack;
    if (track == null) throw StateError('Camera is not active');

    final nextPosition = _cameraPosition == CameraPosition.front
        ? CameraPosition.back
        : CameraPosition.front;
    await track.setCameraPosition(nextPosition);
    return _cameraPosition = nextPosition;
  }

  Future<void> setMicrophoneEnabled(bool enabled) async {
    final participant = _room?.localParticipant;
    if (participant == null) throw StateError('Not connected to a live room');
    await participant.setMicrophoneEnabled(enabled);
  }

  Future<void> disconnect() async {
    final currentRoom = _room;
    _room = null;
    _cameraPosition = CameraPosition.front;
    if (currentRoom == null) return;

    try {
      await currentRoom.disconnect();
    } finally {
      await currentRoom.dispose();
    }
  }
}
