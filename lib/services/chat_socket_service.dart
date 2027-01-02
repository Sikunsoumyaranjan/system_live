import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'api_services.dart';

class ChatSocketService {
  ChatSocketService._();

  static final ChatSocketService instance = ChatSocketService._();

  IO.Socket? _socket;
  String? _socketToken;

  bool get isConnected => _socket?.connected ?? false;

  final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<String> _connectionController =
      StreamController<String>.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;

  Stream<String> get connectionStatus => _connectionController.stream;

  // ==========================================
  // CONNECT TO SOCKET.IO
  // ==========================================

  Future<void> connect() async {
    final token = await ApiService.getToken();
    if (token == null || token.isEmpty) {
      disconnect();
      throw Exception('Authentication token not found. Please log in.');
    }

    final existing = _socket;
    if (existing != null && _socketToken == token) {
      if (!existing.connected) existing.connect();
      return;
    }
    if (existing != null) disconnect();

    final socket = IO.io(
      ApiService.baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableForceNew()
          .setAuth({'token': token})
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionAttempts(10)
          .setReconnectionDelay(1000)
          .build(),
    );

    _socket = socket;
    _socketToken = token;

    socket.onConnect((_) {
      debugPrint('SYSTEM LIVE Socket connected');
      _connectionController.add('connected');
    });

    socket.onDisconnect((reason) {
      debugPrint('SYSTEM LIVE Socket disconnected: $reason');
      _connectionController.add('disconnected');
    });

    socket.onConnectError((error) {
      debugPrint('Socket connection error: $error');
      _connectionController.add('error');
    });

    socket.onError((error) {
      debugPrint('Socket error: $error');
      _connectionController.add('error');
    });

    socket.on('new-message', (data) {
      if (data is Map) {
        final message = Map<String, dynamic>.from(data);

        debugPrint('New chat message received: ${message['id']}');

        if (!_messageController.isClosed) {
          _messageController.add(message);
        }
      }
    });

    socket.connect();
  }

  // ==========================================
  // JOIN CONVERSATION ROOM
  // ==========================================

  Future<bool> joinConversation(int conversationId) async {
    if (conversationId <= 0) {
      throw Exception('Invalid conversation ID');
    }

    await connect();

    final socket = _socket!;

    if (!socket.connected) {
      throw Exception('Socket is not connected');
    }

    final completer = Completer<bool>();

    socket.emitWithAck(
      'join-conversation',
      {'conversationId': conversationId},
      ack: (response) {
        if (response is Map && response['success'] == true) {
          if (!completer.isCompleted) {
            completer.complete(true);
          }
        } else {
          if (!completer.isCompleted) {
            completer.complete(false);
          }

          debugPrint('Join conversation failed: $response');
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () => false,
    );
  }

  // ==========================================
  // LEAVE CONVERSATION ROOM
  // ==========================================

  void leaveConversation(int conversationId) {
    if (_socket == null || !_socket!.connected) return;

    _socket!.emit('leave-conversation', {'conversationId': conversationId});
  }

  // ==========================================
  // DISCONNECT SOCKET
  // ==========================================

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _socketToken = null;

    if (!_connectionController.isClosed) {
      _connectionController.add('disconnected');
    }
  }

  // ==========================================
  // DISPOSE STREAMS
  // ==========================================

  Future<void> dispose() async {
    disconnect();

    await _messageController.close();
    await _connectionController.close();
  }
}
