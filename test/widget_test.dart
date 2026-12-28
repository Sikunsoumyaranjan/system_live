import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system_live/app/app.dart';
import 'package:system_live/app/navigation/main_navigation_screen.dart';
import 'package:system_live/modules/explore/explore_screen.dart';
import 'package:system_live/modules/go_live/go_live_screen.dart';
import 'package:system_live/modules/home/home_screen.dart';
import 'package:system_live/modules/profile/profile_screen.dart';
import 'package:system_live/modules/splash/splash_screen.dart';

void main() {
  testWidgets('Shows the splash and opens the tabs with one navigation bar', (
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
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(SplashScreen, skipOffstage: false), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Trending Creators 🔥'), findsOneWidget);
    expect(find.text('Live Categories'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'gaming');
    await tester.pump();
    expect(find.text('Live Now (1)'), findsOneWidget);
    expect(find.text('Gaming and fun'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    final navigationScaffold = find.byWidgetPredicate(
      (widget) => widget is Scaffold && widget.bottomNavigationBar != null,
      skipOffstage: false,
    );
    expect(navigationScaffold, findsOneWidget);
    Finder navigationBar() => find.byWidget(
      tester.widget<Scaffold>(navigationScaffold).bottomNavigationBar!,
    );

    await tester.tap(find.byTooltip('Open Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('My Wallet'), findsOneWidget);
    expect(navigationScaffold, findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: navigationBar(), matching: find.text('Explore')),
    );
    await tester.pump();
    expect(find.byType(ExploreScreen), findsOneWidget);
    expect(find.text('Popular Categories'), findsOneWidget);
    expect(find.text('Trending Hashtags'), findsOneWidget);
    expect(find.text('Recommended Creators'), findsOneWidget);
    expect(find.text('Chat • Q&A'), findsOneWidget);
    final musicTag = find.text('#Music');
    await tester.ensureVisible(musicTag);
    await tester.tap(musicTag);
    await tester.pump();
    expect(find.text('Music • Fun'), findsOneWidget);
    expect(find.text('Chat • Q&A'), findsNothing);
    await tester.tap(find.text('Creators'));
    await tester.pump();
    expect(find.text('@pooja_24'), findsOneWidget);
    await tester.tap(find.text('Videos'));
    await tester.pump();
    expect(find.text('Music and happiness'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('explore-search')),
      'abcxyz',
    );
    await tester.pump();
    expect(find.text('No videos match your filters.'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pump();
    expect(find.text('Dance challenge'), findsOneWidget);
    expect(navigationScaffold, findsOneWidget);

    await tester.tap(
      find.descendant(
        of: navigationBar(),
        matching: find.byIcon(Icons.videocam_rounded),
      ),
    );
    await tester.pump();
    expect(find.byType(GoLiveScreen), findsOneWidget);
    expect(navigationScaffold, findsOneWidget);

    await tester.tap(
      find.descendant(of: navigationBar(), matching: find.text('Messages')),
    );
    await tester.pump();
    expect(find.byType(PlaceholderScreen), findsOneWidget);
    expect(navigationScaffold, findsOneWidget);

    await tester.tap(
      find.descendant(of: navigationBar(), matching: find.text('Profile')),
    );
    await tester.pump();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(navigationScaffold, findsOneWidget);

    await tester.tap(
      find.descendant(of: navigationBar(), matching: find.text('Home')),
    );
    await tester.pump();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 20));
  });
}
