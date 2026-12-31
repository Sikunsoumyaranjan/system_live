import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:system_live/modules/go_live/go_live_screen.dart';

void main() {
  testWidgets('Go Live opens a video-only preview and releases it on exit', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const methods = MethodChannel('FlutterWebRTC.Method');
    const eventStreams = [
      MethodChannel('FlutterWebRTC.Event'),
      MethodChannel('FlutterWebRTC/Texture1'),
    ];
    final messenger = tester.binding.defaultBinaryMessenger;
    var denied = true;
    final cameraRequests = <Map>[];
    var releasedStreams = 0;
    messenger.setMockMethodCallHandler(methods, (call) async {
      switch (call.method) {
        case 'getUserMedia':
          final constraints = call.arguments['constraints'] as Map;
          cameraRequests.add(constraints);
          if (denied) throw PlatformException(code: 'PermissionDenied');
          return {
            'streamId': 'preview',
            'videoTracks': [
              {
                'id': 'camera',
                'label': 'camera',
                'kind': 'video',
                'enabled': true,
              },
            ],
          };
        case 'createVideoRenderer':
          return {'textureId': 1};
        case 'streamDispose':
          releasedStreams++;
      }
      return null;
    });
    for (final channel in eventStreams) {
      messenger.setMockMethodCallHandler(channel, (_) async => null);
    }
    addTearDown(() {
      messenger.setMockMethodCallHandler(methods, null);
      for (final channel in eventStreams) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const GoLiveScreen()),
              ),
              child: const Text('Open setup'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open setup'));
    await tester.pumpAndSettle();
    expect(cameraRequests, hasLength(1));
    expect(find.text('Retry camera'), findsOneWidget);

    await tester.tap(find.text('Mute'));
    await tester.pump();
    expect(find.text('Unmute'), findsOneWidget);

    denied = false;
    await tester.tap(find.text('Retry camera'));
    await tester.pumpAndSettle();
    expect(cameraRequests, hasLength(2));
    expect(find.byType(VideoTrackRenderer), findsOneWidget);
    expect(find.text('Unmute'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'My live');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('7/50'), findsOneWidget);

    final lifecycle =
        tester.state(find.byType(GoLiveScreen)) as WidgetsBindingObserver;
    lifecycle.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(releasedStreams, 1);

    lifecycle.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(cameraRequests, hasLength(3));
    for (final constraints in cameraRequests) {
      expect(constraints['audio'], isFalse);
      expect(constraints['video'], isA<Map>());
    }
    expect(find.byType(VideoTrackRenderer), findsOneWidget);
    expect(find.text('Unmute'), findsOneWidget);

    final dropdown = find.byType(DropdownButton<String>);
    final audioIcon = find.byIcon(Icons.graphic_eq_rounded);
    expect(
      find.descendant(
        of: dropdown,
        matching: find.byIcon(Icons.videocam_rounded),
      ),
      findsOneWidget,
    );
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    expect(audioIcon, findsOneWidget);
    await tester.tap(find.text('Audio Live').last);
    await tester.pumpAndSettle();
    expect(find.descendant(of: dropdown, matching: audioIcon), findsOneWidget);
    expect(cameraRequests, hasLength(3));
    expect(releasedStreams, 2);
    expect(find.byType(VideoTrackRenderer), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Go Live'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(releasedStreams, 2);
    expect(find.text('Open setup'), findsOneWidget);
  });
}
