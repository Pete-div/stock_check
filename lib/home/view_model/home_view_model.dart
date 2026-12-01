import 'package:stock_check/_lib.dart';

/// Rebuilt (and reloaded) whenever the session token changes, so signing in
/// brings in "Your companies" and signing out removes them.
final homeViewModelProvider = ChangeNotifierProvider<HomeViewModel>((ref) {
  final token = ref.watch(authViewModelProvider.select((a) => a.userToken));
  return HomeViewModel(token: token.isEmpty ? null : token)..load();
});

class HomeViewModel extends BaseViewModel {
  HomeViewModel({HomeService? service, this.token})
    : _service = service ?? locator<HomeService>();

  final HomeService _service;

  /// Bearer token of the signed-in user; null when signed out.
  final String? token;

  HomeResponse? _home;
  HomeResponse? get home => _home;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      var response = await _service.getHome(token: token);
      // An expired or unknown token must not hide the public Today data.
      if (!response.success && token != null && response.code == 401) {
        response = await _service.getHome();
      }
      if (response.success) {
        _home = HomeResponse.fromJson(jsonMap(response.data));
      } else {
        _error = response.msg.isNotEmpty
            ? response.msg
            : 'Could not load today. Try again.';
      }
    } on ErrorResponse catch (e) {
      _error = e.message;
    } catch (e, stack) {
      log('Home failed: $e', stackTrace: stack);
      _error = 'Could not load today. Try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
