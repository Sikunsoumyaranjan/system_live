import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system_live/modules/go_live/live_elapsed_timer.dart';
import 'package:system_live/modules/go_live/live_gift_activity.dart';
import 'package:system_live/modules/go_live/live_gift_leaderboard.dart';
import 'package:system_live/modules/go_live/live_gifts.dart';
import 'package:system_live/modules/go_live/live_viewer_screen.dart';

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
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);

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
      of: find.byType(LiveGiftFeed),
      matching: find.byType(ListView),
    );
    final feedBounds = tester.getRect(feed);
    for (final gift in LiveGift.values) {
      final notice = tester.getRect(
        find.ancestor(
          of: find.text('You sent ${gift.label}'),
          matching: find.byType(LiveGiftNotice),
        ),
      );
      expect(notice.top, greaterThanOrEqualTo(feedBounds.top));
      expect(notice.bottom, lessThanOrEqualTo(feedBounds.bottom));
    }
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

  testWidgets(
    'Gift feed shows at most five rows and scrolls to earlier gifts',
    (tester) async {
      final activity = LiveGiftActivity();
      addTearDown(activity.dispose);
      for (var index = 1; index <= 12; index++) {
        activity.record('Viewer $index', LiveGift.rose);
      }
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 450,
              child: LiveGiftFeed(activity: activity),
            ),
          ),
        ),
      );
      for (var index = 8; index <= 12; index++) {
        expect(
          find.text('Viewer $index sent Rose').hitTestable(),
          findsOneWidget,
        );
      }
      expect(find.text('Viewer 7 sent Rose').hitTestable(), findsNothing);
      await tester.scrollUntilVisible(find.text('Viewer 1 sent Rose'), 150);
      expect(find.text('Viewer 1 sent Rose').hitTestable(), findsOneWidget);
      activity.clear();
      await tester.pump();
    },
  );

  testWidgets('Gift effects play sequentially after more than two gifts', (
    tester,
  ) async {
    final gifts = LiveGiftActivity();
    addTearDown(gifts.dispose);
    await tester.pumpWidget(
      MaterialApp(home: LiveGiftEffects(activity: gifts)),
    );
    for (var index = 0; index < 4; index++) {
      gifts.record('Viewer', LiveGift.rose);
    }
    expect(gifts.history.single.count, 4);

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
