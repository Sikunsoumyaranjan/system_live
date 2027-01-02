import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:system_live/app/widgets/entry_design.dart';
import 'package:system_live/modules/wallet/wallet_screen.dart';

void main() {
  testWidgets('Wallet preview stays usable on a narrow screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var openedGoLive = false;
    await tester.pumpWidget(
      MaterialApp(home: WalletScreen(onGoLive: () => openedGoLive = true)),
    );

    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    expect(find.text('Sample balance'), findsOneWidget);
    expect(tester.getCenter(find.byType(EntryBrand)).dx, closeTo(160, 1));
    final firstAmount = tester.getTopRight(find.text('+₹1,250')).dx;
    final secondAmount = tester.getTopRight(find.text('−₹5,000')).dx;
    expect(firstAmount, greaterThan(290));
    expect(secondAmount, closeTo(firstAmount, 1));

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pump();
    expect(find.text(WalletScreen.previewBalance), findsNothing);
    await tester.tap(find.byTooltip('Show balance'));
    await tester.pump();
    expect(find.text(WalletScreen.previewBalance), findsOneWidget);

    await tester.tap(find.text('Recharge'));
    await tester.pumpAndSettle();
    expect(
      find.text('Coin purchases are unavailable in this preview.'),
      findsOneWidget,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bank Details'));
    await tester.pumpAndSettle();
    expect(
      find.text('Adding a bank account is unavailable in this preview.'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Go Live Now ▸'));
    expect(openedGoLive, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Wallet transaction search filters the sample activity', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: WalletScreen()));
    await tester.tap(find.byTooltip('Search transactions'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'bank');
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    expect(
      find.descendant(of: sheet, matching: find.text('Withdraw to Bank')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('Received Gift from Aman Singh'),
      ),
      findsNothing,
    );
  });
}
