import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system_live/app/navigation/main_navigation_screen.dart';
import 'package:system_live/modules/notifications/notifications_screen.dart';

void main() {
  testWidgets('Notification filters and actions work in a narrow preview', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 680));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: NotificationsScreen()));
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Pooja is Live Now'), findsOneWidget);

    await tester.tap(find.text('Follows'));
    await tester.pumpAndSettle();
    expect(find.text('Pooja is Live Now'), findsNothing);
    await tester.tap(find.text('Follow Back'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);

    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pooja is Live Now'));
    await tester.pumpAndSettle();
    expect(find.text('Viewer preview'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Pooja is Live Now'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications'), findsOneWidget);
  });

  testWidgets('The bell opens Notifications with one shared bottom bar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 720));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FlutterSecureStorage.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
    await tester.pump();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Scaffold && widget.bottomNavigationBar != null,
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });
}
