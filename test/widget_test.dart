import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_check/_lib.dart';
import 'package:stock_check/main.dart';

import 'dividend_fixture.dart';
import 'home_fixture.dart';

class _FakeDividendService extends DividendService {
  @override
  Future<ServerResponse> getCalendar([
    DividendCalendarRequest request = const DividendCalendarRequest(),
  ]) async {
    return ServerResponse(
      data: dividendCalendarJson,
      success: true,
      msg: '',
      code: 200,
    );
  }
}

class _FakeHomeService extends HomeService {
  _FakeHomeService({this.fail = false});

  final bool fail;

  @override
  Future<ServerResponse> getHome({String? token}) async {
    if (fail) throw ErrorResponse('Could not reach the server. Try again');
    return ServerResponse(data: homeJson, success: true, msg: '', code: 200);
  }
}

Future<void> _openApp(
  WidgetTester tester,
  DividendService service, {
  HomeService? home,
}) async {
  // iPhone 16 / 17 logical size.
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  await locator.reset();
  locator.registerSingleton<DividendService>(service);
  locator.registerSingleton<HomeService>(home ?? _FakeHomeService());
  setUpLocator();

  await tester.pumpWidget(const ProviderScope(child: StockCheckApp()));
  expect(find.text(AppInfo.name), findsOneWidget);
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Finder get _homeScroll => find
    .descendant(
      of: find.byType(CustomScrollView).first,
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  testWidgets('home shows live dividends and View all filters them', (
    tester,
  ) async {
    await _openApp(tester, _FakeDividendService());

    expect(find.text('NGX ALL-SHARE INDEX'), findsOneWidget);
    expect(find.text('244,945.54'), findsOneWidget);
    expect(find.text('▼ -0.22%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Conoil Plc'),
      200,
      scrollable: _homeScroll,
    );
    expect(find.text('3 days left to buy'), findsOneWidget);

    for (final text in [
      'Top movers',
      'DANGREF',
      'Follow up to 10 companies',
      'Ikeja Hotel Plc dividend payment',
      'Dangote Refinery shares surge 19.8% on first trading day',
    ]) {
      await tester.scrollUntilVisible(
        find.text(text),
        250,
        scrollable: _homeScroll,
      );
      expect(find.text(text), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('View all'),
      -250,
      scrollable: _homeScroll,
    );
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.text('Paid 118'), findsOneWidget);

    await tester.tap(find.text('To be paid 4'));
    await tester.pumpAndSettle();
    expect(find.text('GTCO'), findsOneWidget);
    expect(find.text('Pays in 2 days'), findsOneWidget);
  });

  testWidgets('home errors show a retry instead of crashing', (tester) async {
    await _openApp(
      tester,
      _FakeDividendService(),
      home: _FakeHomeService(fail: true),
    );
    await tester.scrollUntilVisible(
      find.text('Try again'),
      300,
      scrollable: _homeScroll,
    );
    expect(find.text('Could not reach the server. Try again'), findsOneWidget);
  });

  testWidgets('profile button opens sign in', (tester) async {
    await _openApp(tester, _FakeDividendService());
    await tester.tap(find.bySemanticsLabel('Sign in').first);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.text('Sign in').last);
    await tester.pump();
    expect(find.text('Email address is required'), findsOneWidget);
  });
}
