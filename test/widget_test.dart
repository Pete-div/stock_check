import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stock_check/data/dividends.dart';
import 'package:stock_check/main.dart';
import 'package:stock_check/theme/app_theme.dart';
import 'package:stock_check/utils/dates.dart';

void main() {
  testWidgets('splash leads to the Today home screen', (tester) async {
    // iPhone 16 / 17 logical size.
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StockCheckApp());
    expect(find.text(AppInfo.name), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text("See today's market"), findsOneWidget);
    expect(find.text("Today's filings"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('View all'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Dividends'), findsOneWidget);

    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To be paid'));
    await tester.pumpAndSettle();
    expect(find.text('Awaiting payment'), findsOneWidget);
    expect(find.text('Okomu Oil Palm'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Companies'), findsOneWidget);
  });

  test('last day to buy is the business day before qualification', () {
    // Monday 16 Nov 2026 -> Friday 13 Nov 2026.
    expect(lastDayToBuy(DateTime(2026, 11, 16)), DateTime(2026, 11, 13));
    // Thursday 19 Nov 2026 -> Wednesday 18 Nov 2026.
    expect(lastDayToBuy(DateTime(2026, 11, 19)), DateTime(2026, 11, 18));
  });

  test('dividend status follows the T+1 dates', () {
    final d = Dividend(
      ticker: 'X',
      company: 'X',
      kind: DividendKind.interim,
      amountPerShare: 1,
      qualificationDate: DateTime(2026, 12, 7), // Monday
      paymentDate: DateTime(2026, 12, 15),
    );
    expect(d.lastDayToBuy, DateTime(2026, 12, 4)); // Friday
    expect(d.closureOfRegister, DateTime(2026, 12, 8));
    expect(d.statusOn(DateTime(2026, 12, 4)), DividendStatus.open);
    expect(d.statusOn(DateTime(2026, 12, 7)), DividendStatus.awaitingPayment);
    expect(d.statusOn(DateTime(2026, 12, 15)), DividendStatus.paid);
    expect(d.countdownOn(DateTime(2026, 12, 2)), '2 days left to buy');
  });
}
