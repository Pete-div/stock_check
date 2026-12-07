import 'package:stock_check/_lib.dart';

final authViewModelProvider = ChangeNotifierProvider<AuthViewModel>(
  (ref) => AuthViewModel()..restoreSession(),
);

/// Session state plus the sign-in, sign-up and password-reset flows.
/// Accounts are optional: the app works signed out; signing in unlocks
/// following companies and alerts.
class AuthViewModel extends BaseViewModel {
  AuthViewModel({AuthService? service})
    : _service = service ?? locator<AuthService>();

  final AuthService _service;

  bool get isSignedIn => userToken.isNotEmpty && user != null;

  /// Carried between the forgot-password, code and new-password screens.
  String _resetEmail = '';
  String get resetEmail => _resetEmail;
  String _resetToken = '';

  Future<void> restoreSession() async {
    final token = await UserSharedPreference.getSavedToken();
    final json = await UserSharedPreference.getUser();
    if (token == null || token.isEmpty || json == null) return;
    setUser(UserModel.fromJson(json));
    setUserToken(token);
  }

  Future<bool> _startSession(ServerResponse? response) async {
    if (response == null || !response.success) return false;
    final auth = AuthResponse.fromJson(jsonMap(response.data));
    await UserSharedPreference.saveToken(auth.token);
    await UserSharedPreference.saveUser(auth.user.toJson());
    setUser(auth.user);
    setUserToken(auth.token);
    // Link this device to the user for personal alerts.
    unawaited(FirebaseApi.instance.register());
    return true;
  }

  Future<bool> login(LoginRequest request) async => _startSession(
    await performAPIAction2(
      action: () => _service.login(request),
      loadingMessage: 'Signing in…',
    ),
  );

  Future<bool> register(RegisterRequest request) async => _startSession(
    await performAPIAction2(
      action: () => _service.register(request),
      loadingMessage: 'Creating your account…',
    ),
  );

  Future<bool> forgotPassword(String email) async {
    final response = await performAPIAction2(
      action: () =>
          _service.forgotPassword(ForgotPasswordRequest(email: email)),
      loadingMessage: 'Sending code…',
    );
    if (response?.success != true) return false;
    _resetEmail = email.trim();
    notifyListeners();
    return true;
  }

  Future<bool> verifyResetCode(String code) async {
    final response = await performAPIAction2(
      action: () => _service.verifyResetCode(
        VerifyResetCodeRequest(email: _resetEmail, code: code),
      ),
      loadingMessage: 'Checking code…',
    );
    if (response?.success != true) return false;
    _resetToken = VerifyResetCodeResponse.fromJson(
      jsonMap(response!.data),
    ).resetToken;
    return true;
  }

  Future<bool> resetPassword(String newPassword) async {
    final response = await performAPIAction2(
      action: () => _service.resetPassword(
        ResetPasswordRequest(resetToken: _resetToken, newPassword: newPassword),
      ),
      loadingMessage: 'Updating password…',
    );
    if (response?.success != true) return false;
    _resetToken = '';
    return true;
  }

  Future<void> logout() async {
    final token = userToken;
    // Keep broadcasts, stop this user's personal alerts on this device.
    await FirebaseApi.instance.unlink(authToken: token.isEmpty ? null : token);
    await UserSharedPreference.clearUser();
    setUserToken('');
    clearUser();
    if (token.isNotEmpty) {
      await performAPIAction(
        action: () => _service.logout(token),
        showSuccessToast: true,
      );
    }
  }
}
