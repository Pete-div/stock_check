import 'package:flutter_test/flutter_test.dart';
import 'package:stock_check/_lib.dart';

import 'dividend_fixture.dart';

void main() {
  final calendar = DividendCalendarResponse.fromJson(dividendCalendarJson);

  test('parses the calendar header and counts', () {
    expect(calendar.today, DateTime(2026, 12, 1));
    expect(calendar.openCount, 1);
    expect(calendar.toBePaidCount, 4);
    expect(calendar.paidCount, 118);
    expect(calendar.items, hasLength(5));
    expect(calendar.settlementNote, startsWith('NGX trades settle'));
  });

  test('parses an item, hiding "Unknown" type and keeping nulls', () {
    final conoil = calendar.items.first;
    expect(conoil.ticker, 'CONOIL');
    expect(conoil.type, isNull);
    expect(conoil.sector, isNull);
    expect(conoil.closureDate, isNull);
    expect(conoil.amountLabel, '₦2.00');
    expect(conoil.lastDayToBuy, DateTime(2026, 12, 4));
    expect(conoil.qualificationDate, DateTime(2026, 12, 7));
    expect(conoil.paymentDate, DateTime(2026, 12, 29));
    expect(conoil.window, DividendWindow.open);
    expect(conoil.countdownOn(calendar.today), '3 days left to buy');
    expect(conoil.sourceUrl, contains('koboterminal.com'));
  });

  test('reads window spellings and falls back to dates', () {
    expect(DividendWindowX.tryParse('ToBePaid'), DividendWindow.toBePaid);
    expect(DividendWindowX.tryParse('to_be_paid'), DividendWindow.toBePaid);
    expect(
      DividendWindowX.tryParse('Awaiting payment'),
      DividendWindow.toBePaid,
    );
    expect(DividendWindowX.tryParse('PAID'), DividendWindow.paid);
    expect(DividendWindowX.tryParse('???'), isNull);
    final uba = calendar.items.firstWhere((d) => d.ticker == 'UBA');
    expect(uba.window, DividendWindow.paid);
  });

  test('sorts each window and builds the home preview', () {
    final toBePaid = calendar.itemsIn(DividendWindow.toBePaid);
    expect(toBePaid.map((d) => d.ticker), ['GTCO', 'ZENITHBANK']);
    expect(toBePaid.first.countdownOn(calendar.today), 'Pays in 2 days');
    final paid = calendar.itemsIn(DividendWindow.paid);
    expect(paid.map((d) => d.ticker), ['NASCON', 'UBA']);
    expect(paid.first.countdownOn(calendar.today), 'Paid Tue 20 Oct');
  });

  test('amounts given as strings still parse', () {
    final zenith = calendar.items.firstWhere((d) => d.ticker == 'ZENITHBANK');
    expect(zenith.amountPerShare, 1.25);
    expect(zenith.type, 'Interim');
  });

  test('request only sends the fields that are set', () {
    expect(const DividendCalendarRequest().toQuery(), isEmpty);
    expect(const DividendCalendarRequest(window: 'Open').toQuery(), {
      'window': 'Open',
    });
  });

  test('last day to buy is the business day before qualification', () {
    expect(lastDayToBuy(DateTime(2026, 11, 16)), DateTime(2026, 11, 13));
    expect(lastDayToBuy(DateTime(2026, 11, 19)), DateTime(2026, 11, 18));
  });
}
