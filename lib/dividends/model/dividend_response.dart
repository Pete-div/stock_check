import 'package:intl/intl.dart';
import 'package:stock_check/common/data-models/json_helpers.dart';
import 'package:stock_check/util/dates.dart';

/// Where a dividend is in its life.
enum DividendWindow { open, toBePaid, paid }

extension DividendWindowX on DividendWindow {
  String get label => switch (this) {
    DividendWindow.open => 'Open',
    DividendWindow.toBePaid => 'To be paid',
    DividendWindow.paid => 'Paid',
  };

  /// Reads the API's `window` text leniently ("Open", "ToBePaid",
  /// "to_be_paid", "Awaiting payment"…). Null when it is not recognised.
  static DividendWindow? tryParse(String? raw) {
    final key = (raw ?? '').toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    return switch (key) {
      'open' => DividendWindow.open,
      'tobepaid' ||
      'awaitingpayment' ||
      'pendingpayment' ||
      'qualified' ||
      'closed' => DividendWindow.toBePaid,
      'paid' => DividendWindow.paid,
      _ => null,
    };
  }
}

/// Response of `GET dividends`.
class DividendCalendarResponse {
  const DividendCalendarResponse({
    required this.today,
    required this.settlementNote,
    required this.openCount,
    required this.toBePaidCount,
    required this.paidCount,
    required this.items,
  });

  /// The server's "today", used for every countdown so the app and API agree.
  final DateTime today;
  final String settlementNote;
  final int openCount;
  final int toBePaidCount;
  final int paidCount;
  final List<DividendItem> items;

  factory DividendCalendarResponse.fromJson(Map<String, dynamic> json) {
    final today = jsonDate(json['today']) ?? dateOnly(DateTime.now());
    return DividendCalendarResponse(
      today: dateOnly(today),
      settlementNote: jsonText(json['settlementNote']),
      openCount: jsonInt(json['openCount']),
      toBePaidCount: jsonInt(json['toBePaidCount']),
      paidCount: jsonInt(json['paidCount']),
      items: jsonList(json['items'], (j) => DividendItem.fromJson(j, today)),
    );
  }

  int countFor(DividendWindow window) => switch (window) {
    DividendWindow.open => openCount,
    DividendWindow.toBePaid => toBePaidCount,
    DividendWindow.paid => paidCount,
  };

  /// Items in [window]: open and to-be-paid soonest first, paid newest first.
  List<DividendItem> itemsIn(DividendWindow window) {
    final list = items.where((d) => d.window == window).toList();
    int cmp(DateTime? a, DateTime? b) =>
        (a ?? DateTime(9999)).compareTo(b ?? DateTime(9999));
    switch (window) {
      case DividendWindow.open:
        list.sort((a, b) => cmp(a.lastDayToBuy, b.lastDayToBuy));
      case DividendWindow.toBePaid:
        list.sort((a, b) => cmp(a.paymentDate, b.paymentDate));
      case DividendWindow.paid:
        list.sort((a, b) => cmp(b.paymentDate, a.paymentDate));
    }
    return list;
  }
}

class DividendItem {
  const DividendItem({
    required this.id,
    required this.ticker,
    required this.companyName,
    required this.window,
    required this.amountPerShare,
    required this.currency,
    this.sector,
    this.type,
    this.status,
    this.lastDayToBuy,
    this.qualificationDate,
    this.closureDate,
    this.paymentDate,
    this.agmDate,
    this.registrar,
    this.daysLeftToBuy,
    this.daysLeftLabel,
    this.source,
    this.sourceUrl,
  });

  final int id;
  final String ticker;
  final String companyName;
  final String? sector;

  /// Interim / Final / Special. Null when the API says "Unknown".
  final String? type;
  final String? status;
  final double amountPerShare;
  final String currency;
  final DateTime? lastDayToBuy;
  final DateTime? qualificationDate;
  final DateTime? closureDate;
  final DateTime? paymentDate;
  final DateTime? agmDate;
  final String? registrar;
  final DividendWindow window;
  final int? daysLeftToBuy;
  final String? daysLeftLabel;
  final String? source;
  final String? sourceUrl;

  /// [today] is only used when the API's `window` is missing or unknown.
  factory DividendItem.fromJson(Map<String, dynamic> json, DateTime today) {
    final type = jsonTextOrNull(json['type']);
    final lastDayToBuy = jsonDate(json['lastDayToBuy']);
    final paymentDate = jsonDate(json['paymentDate']);
    return DividendItem(
      id: jsonInt(json['id']),
      ticker: jsonText(json['ticker']),
      companyName:
          jsonTextOrNull(json['companyName']) ?? jsonText(json['ticker']),
      sector: jsonTextOrNull(json['sector']),
      type: type == null || type.toLowerCase() == 'unknown' ? null : type,
      status: jsonTextOrNull(json['status']),
      amountPerShare: jsonDouble(json['amountPerShare']),
      currency: jsonTextOrNull(json['currency']) ?? 'NGN',
      lastDayToBuy: lastDayToBuy,
      qualificationDate: jsonDate(json['qualificationDate']),
      closureDate: jsonDate(json['closureDate']),
      paymentDate: paymentDate,
      agmDate: jsonDate(json['agmDate']),
      registrar: jsonTextOrNull(json['registrar']),
      window:
          DividendWindowX.tryParse(jsonTextOrNull(json['window'])) ??
          _windowFromDates(today, lastDayToBuy, paymentDate),
      daysLeftToBuy: json['daysLeftToBuy'] == null
          ? null
          : jsonInt(json['daysLeftToBuy']),
      daysLeftLabel: jsonTextOrNull(json['daysLeftLabel']),
      source: jsonTextOrNull(json['source']),
      sourceUrl: jsonTextOrNull(json['sourceUrl']),
    );
  }

  static DividendWindow _windowFromDates(
    DateTime today,
    DateTime? lastDayToBuy,
    DateTime? paymentDate,
  ) {
    final d = dateOnly(today);
    if (lastDayToBuy != null && !d.isAfter(lastDayToBuy)) {
      return DividendWindow.open;
    }
    if (paymentDate != null && d.isBefore(paymentDate)) {
      return DividendWindow.toBePaid;
    }
    return DividendWindow.paid;
  }

  /// "₦2.00", or "USD 0.05" for other currencies.
  String get amountLabel {
    final symbol = currency.toUpperCase() == 'NGN' ? '₦' : '$currency ';
    return NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    ).format(amountPerShare);
  }

  /// Short status text, e.g. "3 days left to buy" or "Pays in 5 days".
  String countdownOn(DateTime today) {
    switch (window) {
      case DividendWindow.open:
        if (daysLeftLabel != null) return daysLeftLabel!;
        final n =
            daysLeftToBuy ??
            (lastDayToBuy == null ? null : daysBetween(today, lastDayToBuy!));
        if (n == null) return 'Open';
        if (n <= 0) return 'Last day to buy';
        return n == 1 ? '1 day left to buy' : '$n days left to buy';
      case DividendWindow.toBePaid:
        if (paymentDate == null) return 'Payment date TBA';
        final n = daysBetween(today, paymentDate!);
        if (n <= 0) return 'Pays today';
        return n == 1 ? 'Pays tomorrow' : 'Pays in $n days';
      case DividendWindow.paid:
        return paymentDate == null ? 'Paid' : 'Paid ${shortDate(paymentDate!)}';
    }
  }

  /// Days until the last day to buy (open only); null otherwise.
  int? daysLeftOn(DateTime today) {
    if (window != DividendWindow.open) return null;
    return daysLeftToBuy ??
        (lastDayToBuy == null ? null : daysBetween(today, lastDayToBuy!));
  }
}
