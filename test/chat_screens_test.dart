import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:system_live/modules/chat/chat_screen.dart';
import 'package:system_live/modules/chat/conversation_screen.dart';

void main() {
  testWidgets('An empty inbox can start a chat with an available creator', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 670));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'chat-test-token',
      'user_id': '11',
    });
    int? recipient;
    final client = MockClient((request) async {
      final signature = '${request.method} ${request.url.path}';
      final Object? data = switch (signature) {
        'GET /api/chat/conversations' ||
        'GET /api/chat/conversations/46/messages' => [],
        'GET /api/home' => {
          'trendingCreators': [
            {'id': 11, 'full_name': 'My account'},
            {'id': 12, 'full_name': 'Riya'},
          ],
        },
        'POST /api/chat/conversations' => {'conversation_id': 46},
        _ => null,
      };
      if (signature == 'POST /api/chat/conversations') {
        recipient = (jsonDecode(request.body) as Map)['userId'] as int;
      }
      return http.Response(jsonEncode({'success': true, 'data': data}), 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: ChatScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Sample chats'), findsOneWidget);
      await tester.tap(find.text('New message'));
      await tester.pumpAndSettle();
      expect(find.text('My account'), findsNothing);
      expect(recipient, isNull);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Riya'),
        ),
      );
      await tester.pumpAndSettle();
      expect(recipient, 12);
      expect(
        tester
            .widget<ConversationScreen>(find.byType(ConversationScreen))
            .conversationId,
        46,
      );
      expect(find.text('Riya'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }, () => client);
  });

  testWidgets('Chat opens API conversations and sends text with emoji', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 670));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'chat-test-token',
      'user_id': '11',
    });
    final requests = <String>[];
    String? sent;
    final timestamp = DateTime.now().toIso8601String();
    final client = MockClient((request) async {
      final signature = '${request.method} ${request.url.path}';
      requests.add(signature);
      Object? data;
      switch (signature) {
        case 'GET /api/chat/conversations':
          data = [
            {
              'conversation_id': 42,
              'display_name': 'Pooja',
              'last_message': 'Hi there',
              'last_message_time': timestamp,
              'unread_count': '2',
            },
          ];
        case 'GET /api/chat/conversations/42/messages':
          data = [
            {
              'id': 1,
              'conversation_id': 42,
              'sender_id': 12,
              'sender_name': 'Pooja',
              'message_text': 'Hi there',
              'created_at': timestamp,
            },
          ];
        case 'PUT /api/chat/conversations/42/read':
          data = null;
        case 'POST /api/chat/conversations/42/messages':
          sent = (jsonDecode(request.body) as Map)['messageText'] as String;
          data = {
            'id': 2,
            'conversation_id': 42,
            'sender_id': 11,
            'message_text': sent,
            'created_at': timestamp,
          };
        default:
          return http.Response('{"success":false}', 404);
      }
      return http.Response(jsonEncode({'success': true, 'data': data}), 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: ChatScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('chat-42')), findsOneWidget);
      expect(find.text('Sample chats'), findsNothing);
      expect(find.text('2'), findsOneWidget);
      await tester.tap(find.text('Online'));
      await tester.pumpAndSettle();
      expect(find.text('Online status is unavailable.'), findsOneWidget);
      await tester.tap(find.text('Messages'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('chat-42')));
      await tester.pumpAndSettle();
      expect(find.byType(ConversationScreen), findsOneWidget);
      expect(find.text('Hi there'), findsOneWidget);
      expect(requests, contains('PUT /api/chat/conversations/42/read'));

      await tester.enterText(find.byType(TextField), 'Hello ');
      await tester.tap(find.byTooltip('Pick an emoji'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('😊'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();
      expect(sent, 'Hello 😊');
      expect(find.text('Hello 😊'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }, () => client);
  });

  testWidgets('Sample conversations keep preview messages off the API', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({
      'auth_token': 'chat-test-token',
    });
    final requests = <String>[];
    final client = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      return http.Response('{"success":true,"data":[]}', 200);
    });

    await http.runWithClient(() async {
      await tester.pumpWidget(const MaterialApp(home: ChatScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Sample chats'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('chat--1')));
      await tester.pumpAndSettle();
      expect(find.text('Sample conversation'), findsOneWidget);
      expect(find.text('Hi… are you there? 💕'), findsOneWidget);
      await tester.tap(find.text('Watch Live'));
      await tester.pumpAndSettle();
      expect(find.text('Viewer preview'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Trying the preview');
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();
      expect(find.text('Trying the preview'), findsOneWidget);
      expect(requests, ['GET /api/chat/conversations']);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }, () => client);
  });
}
