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

/// NGX trading session: 10:00 to 14:30 West Africa Time (UTC+1).
({bool open, String label}) ngxSessionStatus(DateTime nowUtc) {
  final wat = nowUtc.toUtc().add(const Duration(hours: 1));
  final minutes = wat.hour * 60 + wat.minute;
  final tradingDay = isBusinessDay(wat);
  if (tradingDay && minutes >= 600 && minutes < 870) {
    return (open: true, label: 'NGX open · closes 2:30 pm WAT');
  }
  if (tradingDay && minutes < 600) {
    return (open: false, label: 'NGX opens 10:00 am WAT');
  }
  return (open: false, label: 'NGX closed');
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
