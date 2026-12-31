import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:system_live/app/app.dart';
import 'package:system_live/app/navigation/main_navigation_screen.dart';
import 'package:system_live/app/routes/app_routes.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/auth/controller/otp_controller.dart';
import 'package:system_live/modules/profile/profile_screen.dart';
import 'package:system_live/services/api_services.dart';

void main() {
  testWidgets('Entry background fills the viewport around narrow content', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: EntryScaffold(child: SizedBox(width: 120, height: 250)),
      ),
    );
    final background = find.byWidgetPredicate(
      (widget) => widget is CustomPaint && widget.child is SafeArea,
    );
    expect(tester.getRect(background), const Rect.fromLTWH(0, 0, 360, 800));
  });

  testWidgets(
    'Shows the light splash and lets guests open onboarding and login',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 866));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      FlutterSecureStorage.setMockInitialValues({
        'auth_token': 'local-test-session',
      });

      await tester.pumpWidget(const SystemLiveApp());
      expect(find.bySemanticsLabel('System Live'), findsOneWidget);
      expect(find.bySemanticsLabel('Loading System Live'), findsOneWidget);
      final background = find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.child is SafeArea,
      );
      expect(tester.getRect(background), const Rect.fromLTWH(0, 0, 390, 866));
      final logo = find.descendant(
        of: find.byType(EntryBrand),
        matching: find.byType(Image),
      );
      expect(tester.getCenter(logo).dx, closeTo(195, .5));
      expect(
        tester.getCenter(find.byType(CircularProgressIndicator)).dx,
        closeTo(195, .5),
      );

      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.byType(MainNavigationScreen), findsOneWidget);
      final navigation = find.byWidgetPredicate(
        (widget) => widget is Scaffold && widget.bottomNavigationBar != null,
      );
      expect(navigation, findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pump();
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Page 1 of 3'), findsOneWidget);
      final liveArtwork = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.endsWith(
              'reference_live.png',
            ),
      );
      expect(tester.getTopLeft(liveArtwork).dy, lessThan(100));
      expect(tester.getCenter(find.text('Next')).dy, lessThan(690));
      expect(
        find.text('Interact, entertain and grow your fanbase on System Live.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Page 2 of 3'), findsOneWidget);
      expect(
        find.text('Chat, follow and connect with amazing creators.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Page 3 of 3'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.text('Login to Continue'), findsOneWidget);
      expect(find.text('Continue with Phone'), findsOneWidget);
      expect(tester.getTopLeft(find.byType(EntryBrand)).dy, lessThan(100));
      final google = find.widgetWithText(
        OutlinedButton,
        'Continue with Google',
      );
      expect(tester.widget<OutlinedButton>(google).onPressed, isNull);

      Get.toNamed(AppRoutes.otp, arguments: {'phone': '+919876543210'});
      await tester.pumpAndSettle();
      expect(find.text('Verify OTP'), findsOneWidget);
      expect(find.text('+91 98765 43210'), findsOneWidget);
      for (var index = 0; index < 6; index++) {
        expect(find.byKey(ValueKey('otp-box-$index')), findsOneWidget);
      }
      expect(tester.getTopLeft(find.text('Verify OTP')).dy, lessThan(160));
      final envelope = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.endsWith(
              'reference_envelope.png',
            ),
      );
      expect(
        tester.getTopLeft(envelope).dy,
        greaterThan(tester.getBottomLeft(find.byType(EntryButton)).dy),
      );
      await tester.enterText(find.byType(TextField), '1a234567');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        '123456',
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Login to Continue'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Logout'),
        250,
        scrollable: find.descendant(
          of: find.byType(ProfileScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      expect(await ApiService.getToken(), isNull);
      expect(find.text('Login to Continue'), findsOneWidget);
      expect(find.byType(MainNavigationScreen), findsNothing);

      final preview = find.text('Preview OTP screen');
      if (OtpController.previewEnabled) {
        await tester.ensureVisible(preview);
        await tester.tap(preview);
        await tester.pumpAndSettle();
        expect(find.text('Preview only · No SMS sent'), findsOneWidget);
        expect(find.text('Try the six-digit code field'), findsOneWidget);
        expect(
          tester.widget<EntryButton>(find.byType(EntryButton)).onPressed,
          isNull,
        );
        await tester.enterText(find.byType(TextField), '123456');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(await ApiService.getToken(), isNull);
        expect(find.text('Verify OTP'), findsOneWidget);
      } else {
        expect(preview, findsNothing);
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 20));
    },
  );
}
