import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system_live/app/app.dart';
import 'package:system_live/modules/auth/views/login_screen.dart';
import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/splash/splash_screen.dart';

void main() {
  testWidgets('Shows the splash, opens Home, and offers sign-in', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/home/system_live_logo.png'),
        tester.element(find.byType(SizedBox)),
      );
    });
    await tester.pumpWidget(const SystemLiveApp());

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.bySemanticsLabel('System Live'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
