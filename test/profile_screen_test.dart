import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:system_live/modules/chat/chat_avatar.dart';
import 'package:system_live/modules/profile/profile_screen.dart';

void main() {
  testWidgets(
    'Profile uses real identity fields and opens a prefilled editor',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      FlutterSecureStorage.setMockInitialValues({
        'auth_token': 'profile-test-token',
      });
      var openedWallet = false;
      var openedNotifications = false;
      var openedGoLive = false;
      final client = MockClient((request) async {
        expect(request.url.path, '/api/profile/me');
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'full_name': 'Maya Rao',
              'username': 'maya_live',
              'date_of_birth': '2000-05-10',
              'gender': 'Female',
              'bio': 'Hello from Maya',
              'role': 'creator',
              'is_verified': true,
              'following_count': 0,
            },
          }),
          200,
        );
      });

      await http.runWithClient(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: ProfileScreen(
              onOpenWallet: () => openedWallet = true,
              onOpenNotifications: () => openedNotifications = true,
              onGoLive: () => openedGoLive = true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('My Profile'), findsOneWidget);
        expect(find.text('Maya Rao'), findsOneWidget);
        expect(find.text('@maya_live'), findsOneWidget);
        expect(find.byTooltip('Verified mobile number'), findsOneWidget);
        expect(find.text('Sample stats'), findsOneWidget);
        expect(find.text('125'), findsOneWidget);
        expect(find.text('48.6K'), findsOneWidget);
        expect(find.text('0'), findsOneWidget);
        expect(find.text('2.4M'), findsOneWidget);
        expect(
          find.text('₹28,500 · Sample', findRichText: true),
          findsOneWidget,
        );
        final photo = tester.getRect(find.byType(ChatAvatar));
        final camera = tester.getRect(find.byTooltip('Change profile photo'));
        expect(camera.width, 27);
        expect(
          (camera.center - photo.center).distance,
          closeTo(photo.width / 2, 2),
          reason: 'Camera $camera should straddle the edge of photo $photo',
        );

        await tester.tap(find.text('Go Live Now'));
        expect(openedGoLive, isTrue);
        await tester.tap(find.text('Wallet & Earnings'));
        expect(openedWallet, isTrue);
        await tester.tap(find.byTooltip('Notifications'));
        expect(openedNotifications, isTrue);

        await tester.binding.setSurfaceSize(const Size(390, 820));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Verified', findRichText: true), findsOneWidget);
        expect(
          tester.getCenter(find.text('Edit Profile')).dx,
          greaterThan(tester.getCenter(find.text('Maya Rao')).dx),
        );
        await tester.tap(find.text('Edit Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Maya Rao'), findsOneWidget);
        expect(find.text('maya_live'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }, () => client);
    },
  );
}
