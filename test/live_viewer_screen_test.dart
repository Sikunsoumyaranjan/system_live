import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system_live/modules/go_live/live_elapsed_timer.dart';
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
    await tester.tap(find.byTooltip('Close live'));
    await tester.pumpAndSettle();
    expect(find.byType(LiveViewerScreen), findsNothing);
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
