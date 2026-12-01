import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_check/_lib.dart';
import 'package:stock_check/main.dart';

import 'dividend_fixture.dart';

class _FakeDividendService extends DividendService {
  _FakeDividendService({this.fail = false});

  final bool fail;

  @override
  Future<ServerResponse> getCalendar([
    DividendCalendarRequest request = const DividendCalendarRequest(),
  ]) async {
    if (fail) throw ErrorResponse('Could not reach the server. Try again');
    return ServerResponse(
      data: dividendCalendarJson,
      success: true,
      msg: '',
      code: 200,
    );
  }
}

Future<void> _openApp(WidgetTester tester, DividendService service) async {
  // iPhone 16 / 17 logical size.
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  await locator.reset();
  locator.registerSingleton<DividendService>(service);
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

    expect(find.text("See today's market"), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('View all'),
      300,
      scrollable: _homeScroll,
    );
    expect(find.text('Dividends'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('CONOIL'),
      200,
      scrollable: _homeScroll,
    );
    expect(find.text('3 days left to buy'), findsOneWidget);

    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(find.text('Paid 118'), findsOneWidget);

    await tester.tap(find.text('To be paid 4'));
    await tester.pumpAndSettle();
    expect(find.text('GTCO'), findsOneWidget);
    expect(find.text('Pays in 2 days'), findsOneWidget);
  });

  testWidgets('dividend errors show a retry instead of crashing', (
    tester,
  ) async {
    await _openApp(tester, _FakeDividendService(fail: true));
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
