import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart' show DataReceivedEvent;
import 'package:system_live/modules/go_live/live_comment.dart';
import 'package:system_live/modules/go_live/live_elapsed_timer.dart';
import 'package:system_live/modules/go_live/live_room_activity.dart';
import 'package:system_live/modules/go_live/live_gift_leaderboard.dart';
import 'package:system_live/modules/go_live/live_gifts.dart';
import 'package:system_live/modules/go_live/live_viewer_screen.dart';
import 'package:system_live/services/livekit_service.dart';

void main() {
  testWidgets('Sample cards open a viewer preview on a narrow screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => const LiveViewerScreen(
                  roomName: null,
                  hostName: 'Creator',
                  title: 'Sample live',
                  cover: '',
                  audioOnly: false,
                ),
              ),
            ),
            child: const Text('Open viewer'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open viewer'));
    await tester.pumpAndSettle();
    expect(find.text('Viewer preview'), findsOneWidget);
    expect(find.text('Creator'), findsOneWidget);
    final composer = find.byType(TextField);
    final send = find.widgetWithIcon(IconButton, Icons.send_rounded);
    expect(tester.widget<TextField>(composer).enabled, isTrue);
    expect(tester.widget<IconButton>(send).onPressed, isNull);

    await tester.enterText(composer, '  ');
    await tester.pump();
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    await tester.enterText(composer, 'Hello live!');
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('You  Hello live!'), findsOneWidget);
    expect(tester.widget<TextField>(composer).controller!.text, isEmpty);

    await tester.enterText(composer, 'From the keyboard');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('You  From the keyboard'), findsOneWidget);

    await tester.tap(find.text('+ Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
    await tester.tap(find.text('Following'));
    await tester.pumpAndSettle();
    expect(find.text('+ Follow'), findsOneWidget);

    await tester.tap(find.text('Send Gift'));
    await tester.pumpAndSettle();
    expect(find.text('Send a gift'), findsOneWidget);
    expect(find.text('Send Rose'), findsOneWidget);
    for (final gift in LiveGift.values) {
      expect(find.text(gift.label), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(LiveGiftPicker), findsNothing);
    expect(find.byType(LiveGiftNotice), findsNothing);

    await tester.tap(find.byTooltip('Open gifts'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crown'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Crown'));
    await tester.pumpAndSettle();
    expect(find.text('You sent Crown'), findsOneWidget);
    expect(find.byType(LiveGiftPicker), findsNothing);

    await tester.enterText(composer, 'After the crown');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    for (final gift in [LiveGift.rose, LiveGift.diamond, LiveGift.heart]) {
      await tester.tap(find.byTooltip('Open gifts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(gift.label));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send ${gift.label}'));
      await tester.pumpAndSettle();
      expect(find.text('You sent ${gift.label}'), findsOneWidget);
    }

    final feed = find.descendant(
      of: find.byType(LiveRoomFeed),
      matching: find.byType(ListView),
    );
    final feedBounds = tester.getRect(feed);
    var previousY = feedBounds.top;
    for (final label in [
      'You sent Crown',
      'You  After the crown',
      'You sent Rose',
      'You sent Diamond',
      'You sent Heart',
    ]) {
      final entry = find.descendant(of: feed, matching: find.text(label));
      final bounds = tester.getRect(entry);
      expect(bounds.top, greaterThan(previousY));
      expect(bounds.bottom, lessThanOrEqualTo(feedBounds.bottom));
      previousY = bounds.top;
    }
    expect(find.text('You  From the keyboard').hitTestable(), findsNothing);
    expect(
      feedBounds.bottom,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(TextField)).dy + 4),
    );

    await tester.tap(find.text('Leaderboard'));
    await tester.pumpAndSettle();
    expect(find.text('Gift Leaderboard'), findsOneWidget);
    expect(find.text('4 gifts'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close live'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveViewerScreen), findsNothing);
  });

  test(
    'Live chat accepts room comments and ignores empty or unrelated packets',
    () {
      expect(
        readLiveComment(
          DataReceivedEvent(
            participant: null,
            data: '  Hello room  '.codeUnits,
            topic: LiveKitService.liveChatTopic,
          ),
        ),
        (sender: 'Viewer', message: 'Hello room'),
      );
      expect(
        readLiveComment(
          DataReceivedEvent(
            participant: null,
            data: '   '.codeUnits,
            topic: LiveKitService.liveChatTopic,
          ),
        ),
        isNull,
      );
      expect(
        readLiveComment(
          DataReceivedEvent(
            participant: null,
            data: 'rose'.codeUnits,
            topic: LiveGift.topic,
          ),
        ),
        isNull,
      );
    },
  );

  testWidgets('Mixed activity shows five rows and scrolls to earlier entries', (
    tester,
  ) async {
    final activity = LiveRoomActivity();
    addTearDown(activity.dispose);
    for (var index = 1; index <= 12; index++) {
      if (index.isEven) {
        activity.recordGift('Viewer $index', LiveGift.rose);
      } else {
        activity.recordComment((sender: 'Viewer $index', message: 'Hi'));
      }
    }
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(height: 450, child: LiveRoomFeed(activity: activity)),
        ),
      ),
    );
    for (var index = 8; index <= 12; index++) {
      final label = index.isEven
          ? 'Viewer $index sent Rose'
          : 'Viewer $index  Hi';
      expect(find.text(label).hitTestable(), findsOneWidget);
    }
    expect(find.text('Viewer 7  Hi').hitTestable(), findsNothing);
    await tester.scrollUntilVisible(find.text('Viewer 1  Hi'), 150);
    expect(find.text('Viewer 1  Hi').hitTestable(), findsOneWidget);
    activity.clear();
    await tester.pump();
  });

  testWidgets('Gift effects play sequentially after more than two gifts', (
    tester,
  ) async {
    final gifts = LiveRoomActivity();
    addTearDown(gifts.dispose);
    await tester.pumpWidget(
      MaterialApp(home: LiveGiftEffects(activity: gifts)),
    );
    for (var index = 0; index < 4; index++) {
      gifts.recordGift('Viewer', LiveGift.rose);
    }
    expect((gifts.history.single as GiftNotice).count, 4);

    await tester.pump();
    for (var count = 1; count <= 4; count++) {
      expect(find.text('×$count'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1200));
    }
    expect(find.byType(LiveGiftImage), findsNothing);
  });

  test(
    'Leaderboard snapshots preserve gift counts and reject invalid entries',
    () {
      final scores = LiveGiftLeaderboard();
      scores.record('viewer-1', 'One');
      scores.record('viewer-2', 'Two');
      scores.record('viewer-2', 'Two');

      expect(LiveGiftLeaderboard.readSnapshot(scores.snapshot()), [
        (name: 'Two', count: 2),
        (name: 'One', count: 1),
      ]);
      expect(
        LiveGiftLeaderboard.readSnapshot(
          '[{"name":"One","count":-1}]'.codeUnits,
        ),
        isNull,
      );
    },
  );

  test('Gift packets resolve only to supported gifts', () {
    for (final gift in LiveGift.values) {
      expect(LiveGift.fromPayload(gift.payload), gift);
    }
    expect(LiveGift.fromPayload('unknown'.codeUnits), isNull);
    expect(LiveGift.fromPayload(List.filled(32, 97)), isNull);
  });

  testWidgets('Live timer advances and handles streams longer than an hour', (
    tester,
  ) async {
    var elapsed = const Duration(seconds: 59);
    await tester.pumpWidget(
      MaterialApp(home: LiveElapsedTimer(elapsed: () => elapsed)),
    );
    expect(find.text('LIVE  00:59'), findsOneWidget);

    elapsed += const Duration(seconds: 1);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('LIVE  01:00'), findsOneWidget);

    elapsed = const Duration(hours: 1, seconds: 5);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('LIVE  1:00:05'), findsOneWidget);
  });
}
