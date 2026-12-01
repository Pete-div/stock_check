import 'package:flutter_test/flutter_test.dart';
import 'package:stock_check/_lib.dart';

import 'home_fixture.dart';

/// 2026-12-01 is a Tuesday. WAT = UTC+1.
DateTime wat(int h, int m, {int day = 1}) =>
    DateTime.utc(2026, 12, day, h - 1, m);

void main() {
  group('NGX session clock', () {
    test('closed before 9:30, pre-open 9:30, open 10:00 to 16:00', () {
      expect(ngxSessionStatus(wat(9, 29)).phase, MarketPhase.closed);
      expect(ngxSessionStatus(wat(9, 29)).label, 'NGX opens 10:00 am WAT');
      expect(ngxSessionStatus(wat(9, 30)).phase, MarketPhase.preOpen);
      expect(
        ngxSessionStatus(wat(9, 45)).label,
        'Pre-open · trading starts 10:00 am WAT',
      );
      expect(ngxSessionStatus(wat(10, 0)).phase, MarketPhase.open);
      expect(
        ngxSessionStatus(wat(15, 59)).label,
        'NGX open · closes 4:00 pm WAT',
      );
      expect(ngxSessionStatus(wat(16, 0)).phase, MarketPhase.closed);
    });

    test('weekends are closed', () {
      expect(ngxSessionStatus(wat(11, 0, day: 5)).phase, MarketPhase.closed);
    });

    test('clock labels', () {
      expect(clockLabel('16:00'), '4:00 pm');
      expect(clockLabel('09:30'), '9:30 am');
      expect(clockLabel('12:05'), '12:05 pm');
    });
  });

  group('HomeResponse', () {
    final home = HomeResponse.fromJson(homeJson);

    test('parses market, pulse and lists', () {
      expect(home.market.phase, MarketPhase.closed);
      expect(home.market.close, '16:00');
      expect(home.marketPulse!.asi, 244945.54);
      expect(home.marketPulse!.advancers, 26);
      expect(home.todaysFilings.single.type, FilingType.results);
      expect(home.dividends.single.window, DividendWindow.open);
      expect(home.yourCompanies, isNull);
      expect(home.topMovers!.gainers.single.ticker, 'DANGREF');
      expect(home.news.single.source, 'Nairametrics');
      expect(home.thisWeek.map((e) => e.kind), [
        EventKind.payment,
        EventKind.qualification,
      ]);
    });

    test('API label is used for the same phase; clock takes over later', () {
      // 17:32 WAT: both say closed, so the richer API label wins.
      expect(
        home.market.statusAt(wat(17, 32)).label,
        startsWith('NGX closed · opens Wed'),
      );
      // Next morning the snapshot is stale; the clock decides.
      expect(home.market.statusAt(wat(10, 30, day: 2)).phase, MarketPhase.open);
    });

    test('API "closed" during trading hours wins (holiday)', () {
      final holiday = MarketStatus.fromJson({
        'phase': 'Closed',
        'isOpen': false,
        'label': 'NGX closed for a public holiday',
        'date': '2026-12-01',
      });
      final s = holiday.statusAt(wat(11, 0));
      expect(s.phase, MarketPhase.closed);
      expect(s.label, 'NGX closed for a public holiday');
    });

    test('signed-in companies with report card, event and plan', () {
      final c = HomeResponse.fromJson(homeSignedInJson).yourCompanies!.single;
      expect(c.price, 245.5);
      expect(c.reportCard!.grades, [
        Grade.green,
        Grade.amber,
        Grade.red,
        Grade.amber,
      ]);
      expect(c.nextEvent!.title, 'Results expected');
      expect(c.plan!.buyPrice, 225);
      expect(c.hasNewsToday, isTrue);
    });

    test('formatters', () {
      expect(formatChange(-0.22), '-0.22%');
      expect(formatChange(20.52), '+20.52%');
      expect(formatPrice(632.72), '₦632.72');
    });
  });
}
