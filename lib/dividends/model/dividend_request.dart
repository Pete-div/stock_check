/// Query for `GET dividends`. Every field is optional; only the ones
/// set are sent, so the default request asks for the whole calendar.
class DividendCalendarRequest {
  const DividendCalendarRequest({this.window, this.ticker});

  /// e.g. `Open`, `ToBePaid`, `Paid`.
  final String? window;
  final String? ticker;

  Map<String, dynamic> toQuery() => {
    if (window != null && window!.isNotEmpty) 'window': window,
    if (ticker != null && ticker!.isNotEmpty) 'ticker': ticker,
  };
}
