import 'package:intl/intl.dart';
import 'package:stock_check/_lib.dart';

/// Response of `GET home`: everything the Today screen needs.
class HomeResponse {
  const HomeResponse({
    required this.market,
    required this.todaysFilings,
    required this.dividends,
    required this.news,
    required this.thisWeek,
    this.marketPulse,
    this.ngxMarketUrl,
    this.yourCompanies,
    this.topMovers,
  });

  final MarketStatus market;
  final MarketPulse? marketPulse;
  final String? ngxMarketUrl;
  final List<TodaysFiling> todaysFilings;
  final List<DividendItem> dividends;

  /// Null when signed out (the API only sends it with a bearer token).
  final List<FollowedCompanyItem>? yourCompanies;
  final TopMovers? topMovers;
  final List<NewsItem> news;
  final List<WeekEvent> thisWeek;

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    final market = MarketStatus.fromJson(jsonMap(json['market']));
    final today = market.date ?? dateOnly(DateTime.now());
    return HomeResponse(
      market: market,
      marketPulse: json['marketPulse'] is Map
          ? MarketPulse.fromJson(jsonMap(json['marketPulse']))
          : null,
      ngxMarketUrl: jsonTextOrNull(json['ngxMarketUrl']),
      todaysFilings: jsonList(json['todaysFilings'], TodaysFiling.fromJson),
      dividends: jsonList(
        json['dividends'],
        (j) => DividendItem.fromJson(j, today),
      ),
      yourCompanies: json['yourCompanies'] is List
          ? jsonList(json['yourCompanies'], FollowedCompanyItem.fromJson)
          : null,
      topMovers: json['topMovers'] is Map
          ? TopMovers.fromJson(jsonMap(json['topMovers']))
          : null,
      news: jsonList(json['news'], NewsItem.fromJson),
      thisWeek: jsonList(json['thisWeek'], WeekEvent.fromJson),
    );
  }
}

class MarketStatus {
  const MarketStatus({
    required this.isOpen,
    required this.label,
    this.phase,
    this.date,
    this.nowLagos,
    this.nextOpen,
    this.closesAt,
    this.preOpen = '09:30',
    this.open = '10:00',
    this.close = '16:00',
  });

  final MarketPhase? phase;
  final bool isOpen;
  final String label;

  /// Trading date in Lagos.
  final DateTime? date;
  final DateTime? nowLagos;
  final DateTime? nextOpen;
  final DateTime? closesAt;
  final String preOpen;
  final String open;
  final String close;

  factory MarketStatus.fromJson(Map<String, dynamic> json) {
    final phaseKey = jsonText(
      json['phase'],
    ).toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    return MarketStatus(
      phase: switch (phaseKey) {
        'open' => MarketPhase.open,
        'preopen' || 'premarket' => MarketPhase.preOpen,
        'closed' => MarketPhase.closed,
        _ => null,
      },
      isOpen: jsonBool(json['isOpen']),
      label: jsonText(json['label']),
      date: jsonDate(json['date']),
      // Keep the instant; convert to WAT only for display.
      nowLagos: DateTime.tryParse(jsonText(json['nowLagos'])),
      nextOpen: DateTime.tryParse(jsonText(json['nextOpen'])),
      closesAt: DateTime.tryParse(jsonText(json['closesAt'])),
      preOpen: jsonTextOrNull(json['preOpen']) ?? '09:30',
      open: jsonTextOrNull(json['open']) ?? '10:00',
      close: jsonTextOrNull(json['close']) ?? '16:00',
    );
  }

  /// Status at [nowUtc]. The clock decides the phase so the label stays live
  /// between refreshes; the API's label is used whenever it describes the
  /// same phase on the same day, and wins when it says the market is closed
  /// during normal hours (a public holiday or halt).
  ({MarketPhase phase, String label}) statusAt(DateTime nowUtc) {
    final local = ngxSessionStatus(
      nowUtc,
      preOpen: preOpen,
      open: open,
      close: close,
    );
    final apiPhase = phase ?? (isOpen ? MarketPhase.open : MarketPhase.closed);
    final watDate = dateOnly(nowUtc.toUtc().add(const Duration(hours: 1)));
    final sameDay = date != null && dateOnly(date!) == watDate;
    if (!sameDay || label.isEmpty) return local;
    if (apiPhase == local.phase) return (phase: apiPhase, label: label);
    if (apiPhase == MarketPhase.closed && local.phase != MarketPhase.closed) {
      return (phase: MarketPhase.closed, label: label);
    }
    return local;
  }
}

final _ngn2 = NumberFormat.currency(symbol: '₦', decimalDigits: 2);
final _plain2 = NumberFormat('#,##0.00');
final _compact = NumberFormat.compact();
final _compactNgn = NumberFormat.compactCurrency(symbol: '₦', decimalDigits: 2);

String formatPrice(double v) => _ngn2.format(v);
String formatIndex(double v) => _plain2.format(v);
String formatCompact(num v) => _compact.format(v);
String formatCompactNaira(num v) => _compactNgn.format(v);
String formatChange(double pct) =>
    '${pct > 0 ? '+' : ''}${pct.toStringAsFixed(2)}%';

/// Delayed market summary (ASI, breadth, turnover).
class MarketPulse {
  const MarketPulse({
    required this.asi,
    required this.asiChangePercent,
    required this.advancers,
    required this.decliners,
    required this.unchanged,
    this.tradeDate,
    this.marketCap,
    this.value,
    this.volume,
    this.deals,
    this.asOf,
    this.delayNote,
  });

  final DateTime? tradeDate;
  final double asi;
  final double asiChangePercent;
  final double? marketCap;
  final double? value;
  final double? volume;
  final int? deals;
  final int advancers;
  final int decliners;
  final int unchanged;
  final DateTime? asOf;
  final String? delayNote;

  factory MarketPulse.fromJson(Map<String, dynamic> json) => MarketPulse(
    tradeDate: jsonDate(json['tradeDate']),
    asi: jsonDouble(json['asi']),
    asiChangePercent: jsonDouble(json['asiChangePercent']),
    marketCap: jsonDoubleOrNull(json['marketCap']),
    value: jsonDoubleOrNull(json['value']),
    volume: jsonDoubleOrNull(json['volume']),
    deals: json['deals'] == null ? null : jsonInt(json['deals']),
    advancers: jsonInt(json['advancers']),
    decliners: jsonInt(json['decliners']),
    unchanged: jsonInt(json['unchanged']),
    asOf: jsonDate(json['asOf']),
    delayNote: jsonTextOrNull(json['delayNote']),
  );
}

class TodaysFiling {
  const TodaysFiling({
    required this.id,
    required this.ticker,
    required this.companyName,
    required this.type,
    required this.typeLabel,
    required this.title,
    this.summary,
    this.filedAt,
    this.url,
  });

  final int id;
  final String ticker;
  final String companyName;
  final FilingType type;
  final String typeLabel;
  final String title;
  final String? summary;
  final DateTime? filedAt;
  final String? url;

  factory TodaysFiling.fromJson(Map<String, dynamic> json) {
    final rawType = jsonTextOrNull(json['type']);
    return TodaysFiling(
      id: jsonInt(json['id']),
      ticker: jsonText(json['ticker']),
      companyName:
          jsonTextOrNull(json['companyName']) ?? jsonText(json['ticker']),
      type: FilingTypeX.parse(rawType),
      typeLabel: rawType ?? 'Filing',
      title: jsonText(json['title']),
      summary: jsonTextOrNull(json['summary']),
      filedAt: jsonDate(json['filedAt']),
      url: jsonTextOrNull(json['url']),
    );
  }
}

/// The user's five-line plan for a followed company.
class CompanyPlan {
  const CompanyPlan({
    this.fairValue,
    this.fairValueNote,
    this.buyPrice,
    this.catalyst,
    this.catalystDate,
    this.proveMeWrong,
    this.positionSizePercent,
  });

  final double? fairValue;
  final String? fairValueNote;
  final double? buyPrice;
  final String? catalyst;
  final DateTime? catalystDate;
  final String? proveMeWrong;
  final double? positionSizePercent;

  factory CompanyPlan.fromJson(Map<String, dynamic> json) => CompanyPlan(
    fairValue: jsonDoubleOrNull(json['fairValue']),
    fairValueNote: jsonTextOrNull(json['fairValueNote']),
    buyPrice: jsonDoubleOrNull(json['buyPrice']),
    catalyst: jsonTextOrNull(json['catalyst']),
    catalystDate: jsonDate(json['catalystDate']),
    proveMeWrong: jsonTextOrNull(json['proveMeWrong']),
    positionSizePercent: jsonDoubleOrNull(json['positionSizePercent']),
  );
}

/// Next dated event for a followed company. The API shape is not final, so
/// common field names are accepted.
class CompanyEvent {
  const CompanyEvent({required this.title, this.date});

  final String title;
  final DateTime? date;

  static CompanyEvent? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final json = jsonMap(raw);
    final title =
        jsonTextOrNull(json['title']) ??
        jsonTextOrNull(json['label']) ??
        jsonTextOrNull(json['kind']) ??
        jsonTextOrNull(json['type']);
    if (title == null) return null;
    return CompanyEvent(title: title, date: jsonDate(json['date']));
  }
}

/// Four report-card grades: momentum, quality, dividends, red flags.
/// Accepts `{momentum: "Green", ...}` or `{grades: [...]}`.
class ReportCardGrades {
  const ReportCardGrades(this.grades);

  final List<Grade?> grades;

  static ReportCardGrades? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final json = jsonMap(raw);
    final list = json['grades'];
    final grades = list is List
        ? [
            for (var i = 0; i < 4; i++)
              i < list.length ? GradeX.parse(list[i]) : null,
          ]
        : [
            GradeX.parse(json['momentum'] ?? json['earningsMomentum']),
            GradeX.parse(json['quality'] ?? json['earningsQuality']),
            GradeX.parse(
              json['dividends'] ?? json['dividend'] ?? json['dividendRecord'],
            ),
            GradeX.parse(json['redFlags'] ?? json['redFlag']),
          ];
    return grades.every((g) => g == null) ? null : ReportCardGrades(grades);
  }
}

class FollowedCompanyItem {
  const FollowedCompanyItem({
    required this.id,
    required this.ticker,
    required this.name,
    this.sector,
    this.price,
    this.changePercent,
    this.buyPriceDistancePercent,
    this.buyPriceLabel,
    this.hasNewsToday = false,
    this.reportCard,
    this.nextEvent,
    this.plan,
  });

  final int id;
  final String ticker;
  final String name;
  final String? sector;
  final double? price;
  final double? changePercent;
  final double? buyPriceDistancePercent;
  final String? buyPriceLabel;
  final bool hasNewsToday;
  final ReportCardGrades? reportCard;
  final CompanyEvent? nextEvent;
  final CompanyPlan? plan;

  factory FollowedCompanyItem.fromJson(Map<String, dynamic> json) =>
      FollowedCompanyItem(
        id: jsonInt(json['id']),
        ticker: jsonText(json['ticker']),
        name: jsonTextOrNull(json['name']) ?? jsonText(json['ticker']),
        sector: jsonTextOrNull(json['sector']),
        price: jsonDoubleOrNull(json['price']),
        changePercent: jsonDoubleOrNull(json['changePercent']),
        buyPriceDistancePercent: jsonDoubleOrNull(
          json['buyPriceDistancePercent'],
        ),
        buyPriceLabel: jsonTextOrNull(json['buyPriceLabel']),
        hasNewsToday: jsonBool(json['hasNewsToday']),
        reportCard: ReportCardGrades.tryParse(json['reportCard']),
        nextEvent: CompanyEvent.tryParse(json['nextEvent']),
        plan: json['plan'] is Map
            ? CompanyPlan.fromJson(jsonMap(json['plan']))
            : null,
      );
}

class TopMovers {
  const TopMovers({
    required this.gainers,
    required this.losers,
    this.tradeDate,
  });

  final DateTime? tradeDate;
  final List<Mover> gainers;
  final List<Mover> losers;

  factory TopMovers.fromJson(Map<String, dynamic> json) => TopMovers(
    tradeDate: jsonDate(json['tradeDate']),
    gainers: jsonList(json['gainers'], Mover.fromJson),
    losers: jsonList(json['losers'], Mover.fromJson),
  );
}

class Mover {
  const Mover({
    required this.ticker,
    required this.name,
    required this.price,
    required this.changePercent,
    this.value,
    this.why,
  });

  final String ticker;
  final String name;
  final double price;
  final double changePercent;
  final double? value;
  final String? why;

  factory Mover.fromJson(Map<String, dynamic> json) => Mover(
    ticker: jsonText(json['ticker']),
    name: jsonTextOrNull(json['name']) ?? jsonText(json['ticker']),
    price: jsonDouble(json['price']),
    changePercent: jsonDouble(json['changePercent']),
    value: jsonDoubleOrNull(json['value']),
    why: jsonTextOrNull(json['why']),
  );
}

class NewsItem {
  const NewsItem({
    required this.id,
    required this.headline,
    required this.source,
    this.url,
    this.publishedAt,
    this.tickers = const [],
  });

  final int id;
  final String headline;
  final String source;
  final String? url;
  final DateTime? publishedAt;
  final List<String> tickers;

  factory NewsItem.fromJson(Map<String, dynamic> json) => NewsItem(
    id: jsonInt(json['id']),
    headline: jsonText(json['headline']),
    source: jsonText(json['source']),
    url: jsonTextOrNull(json['url']),
    publishedAt: jsonDate(json['publishedAt']),
    tickers: jsonStringList(json['tickers']),
  );
}

class WeekEvent {
  const WeekEvent({
    required this.date,
    required this.kind,
    required this.title,
    this.detail,
    this.ticker,
  });

  final DateTime date;
  final EventKind kind;
  final String title;
  final String? detail;
  final String? ticker;

  Color get color => kind.color;
  IconData get icon => kind.icon;

  factory WeekEvent.fromJson(Map<String, dynamic> json) => WeekEvent(
    date: jsonDate(json['date']) ?? dateOnly(DateTime.now()),
    kind: EventKindX.parse(jsonTextOrNull(json['kind'])),
    title: jsonText(json['title']),
    detail: jsonTextOrNull(json['subtitle']),
    ticker: jsonTextOrNull(json['ticker']),
  );
}
