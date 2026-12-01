const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String weekdayName(DateTime d) => _weekdays[d.weekday - 1];
String weekdayShort(DateTime d) => weekdayName(d).substring(0, 3);
String monthShort(DateTime d) => _months[d.month - 1].substring(0, 3);

/// "Friday, 13 November"
String longDate(DateTime d) =>
    '${weekdayName(d)}, ${d.day} ${_months[d.month - 1]}';

/// "Mon 16 Nov"
String shortDate(DateTime d) => '${weekdayShort(d)} ${d.day} ${monthShort(d)}';

/// Nigerian public holidays that close the NGX. Fill from the official
/// calendar each year; ad-hoc holidays are declared by the FG at short notice.
final Set<DateTime> ngxHolidays = {};

bool isBusinessDay(DateTime d) =>
    d.weekday <= DateTime.friday && !ngxHolidays.contains(dateOnly(d));

/// NGX settles T+1 since 1 June 2026, so the last day to buy is one business
/// day before the qualification date.
DateTime lastDayToBuy(DateTime qualificationDate) {
  var d = dateOnly(qualificationDate);
  do {
    d = DateTime(d.year, d.month, d.day - 1);
  } while (!isBusinessDay(d));
  return d;
}

enum MarketPhase { preOpen, open, closed }

/// "16:00" -> minutes after midnight (960). Falls back on bad input.
int _minutesOf(String hhmm, int fallback) {
  final parts = hhmm.split(':');
  if (parts.length < 2) return fallback;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  return h == null || m == null ? fallback : h * 60 + m;
}

/// "16:00" -> "4:00 pm".
String clockLabel(String hhmm) {
  final mins = _minutesOf(hhmm, 0);
  final h = mins ~/ 60;
  final m = (mins % 60).toString().padLeft(2, '0');
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:$m ${h < 12 ? 'am' : 'pm'}';
}

/// NGX session in West Africa Time (UTC+1): pre-open from 9:30, trading
/// 10:00 to 16:00. Hours can be overridden with the API's values.
({MarketPhase phase, String label}) ngxSessionStatus(
  DateTime nowUtc, {
  String preOpen = '09:30',
  String open = '10:00',
  String close = '16:00',
}) {
  final wat = nowUtc.toUtc().add(const Duration(hours: 1));
  final minutes = wat.hour * 60 + wat.minute;
  final tradingDay = isBusinessDay(wat);
  final preMin = _minutesOf(preOpen, 570);
  final openMin = _minutesOf(open, 600);
  final closeMin = _minutesOf(close, 960);

  if (tradingDay && minutes >= openMin && minutes < closeMin) {
    return (
      phase: MarketPhase.open,
      label: 'NGX open · closes ${clockLabel(close)} WAT',
    );
  }
  if (tradingDay && minutes >= preMin && minutes < openMin) {
    return (
      phase: MarketPhase.preOpen,
      label: 'Pre-open · trading starts ${clockLabel(open)} WAT',
    );
  }
  if (tradingDay && minutes < preMin) {
    return (
      phase: MarketPhase.closed,
      label: 'NGX opens ${clockLabel(open)} WAT',
    );
  }
  return (phase: MarketPhase.closed, label: 'NGX closed');
}

/// "now", "5m", "3h", "2d" since [time].
String timeAgo(DateTime time, [DateTime? now]) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'now';
  if (diff.inHours < 1) return '${diff.inMinutes}m';
  if (diff.inDays < 1) return '${diff.inHours}h';
  return '${diff.inDays}d';
}

/// Moves [n] business days forward (or back when negative) from [from].
DateTime addBusinessDays(DateTime from, int n) {
  var d = dateOnly(from);
  final step = n.sign;
  var left = n.abs();
  while (left > 0) {
    d = DateTime(d.year, d.month, d.day + step);
    if (isBusinessDay(d)) left--;
  }
  return d;
}

/// Whole calendar days from [a] to [b], ignoring time of day and DST.
int daysBetween(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
