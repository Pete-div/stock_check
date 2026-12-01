import 'package:stock_check/_lib.dart';

final dividendViewModelProvider = ChangeNotifierProvider<DividendViewModel>(
  (ref) => DividendViewModel()..load(),
);

/// Loads the dividend calendar once and serves both the home preview and the
/// full list.
class DividendViewModel extends BaseViewModel {
  DividendViewModel({DividendService? service})
    : _service = service ?? locator<DividendService>();

  final DividendService _service;

  DividendCalendarResponse? _calendar;
  DividendCalendarResponse? get calendar => _calendar;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Null means "All".
  DividendWindow? _filter;
  DividendWindow? get filter => _filter;

  void setFilter(DividendWindow? window) {
    if (_filter == window) return;
    _filter = window;
    notifyListeners();
  }

  DateTime get today => _calendar?.today ?? dateOnly(DateTime.now());

  /// Up to [count] dividends for the home screen: open ones by last day to
  /// buy, then ones still to be paid by payment date.
  List<DividendItem> preview({int count = 3}) {
    final c = _calendar;
    if (c == null) return const [];
    return [
      ...c.itemsIn(DividendWindow.open),
      ...c.itemsIn(DividendWindow.toBePaid),
    ].take(count).toList();
  }

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _service.getCalendar();
      if (response.success) {
        _calendar = DividendCalendarResponse.fromJson(jsonMap(response.data));
      } else {
        _error = response.msg.isNotEmpty
            ? response.msg
            : 'Could not load dividends. Try again.';
      }
    } on ErrorResponse catch (e) {
      _error = e.message;
    } catch (e, stack) {
      log('Dividend calendar failed: $e', stackTrace: stack);
      _error = 'Could not load dividends. Try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
