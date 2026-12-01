import 'package:stock_check/_lib.dart';


class AuthService extends BaseService {
  static const _demoDelay = Duration(milliseconds: 900);

  Future<ServerResponse> _demo(
    Map<String, dynamic> data, {
    String msg = 'Successful',
  }) async {
    await Future<void>.delayed(_demoDelay);
    return ServerResponse(data: data, msg: msg, success: true, code: 200);
  }

  Map<String, dynamic> _demoUser(
    String email, {
    String first = 'Ada',
    String last = 'Okafor',
    String phone = '',
  }) => {
    'userId': 'demo-user',
    'userName': email.split('@').first,
    'firstName': first,
    'lastName': last,
    'email': email,
    'phoneNumber': phone,
    'phoneVerified': false,
  };

  // return postRequest(ApiPaths.login, body: request.toJson(), label: 'Login');
  Future<ServerResponse> login(LoginRequest request) => _demo({
    'token': 'demo-token-${DateTime.now().millisecondsSinceEpoch}',
    'user': _demoUser(request.email),
  }, msg: 'Welcome back');

  // return postRequest(ApiPaths.register, body: request.toJson(), label: 'Register');
  Future<ServerResponse> register(RegisterRequest request) => _demo({
    'token': 'demo-token-${DateTime.now().millisecondsSinceEpoch}',
    'user': _demoUser(
      request.email,
      first: request.firstName,
      last: request.lastName,
      phone: request.phoneNumber,
    ),
  }, msg: 'Account created');

  // return postRequest(ApiPaths.forgotPassword, body: request.toJson(), label: 'Forgot Password');
  Future<ServerResponse> forgotPassword(ForgotPasswordRequest request) =>
      _demo({}, msg: 'We sent a 6-digit code to ${request.email}');

  // return postRequest(ApiPaths.verifyResetCode, body: request.toJson(), label: 'Verify Reset Code');
  Future<ServerResponse> verifyResetCode(VerifyResetCodeRequest request) =>
      _demo({'resetToken': 'demo-reset-token'}, msg: 'Code verified');

  // return postRequest(ApiPaths.resetPassword, body: request.toJson(), label: 'Reset Password');
  Future<ServerResponse> resetPassword(ResetPasswordRequest request) =>
      _demo({}, msg: 'Password updated');

  // return postRequest(ApiPaths.logout, token: token, label: 'Logout');
  Future<ServerResponse> logout(String token) => _demo({}, msg: 'Signed out');
}
