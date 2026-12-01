import 'package:boldtron_driver/_lib.dart';

/// Rider auth API.
///
/// The backend is not ready yet, so every call returns demo data after a short
/// delay. Each method notes the endpoint it will hit; when the API lands,
/// replace the body with the commented `postRequest` / `getRequest` call.
class AuthService extends BaseService {
  static const _demoDelay = Duration(milliseconds: 1200);

  Future<ServerResponse> _demo(
    Map<String, dynamic> data, {
    String msg = 'Successful',
    bool success = true,
  }) async {
    await Future.delayed(_demoDelay);
    return ServerResponse(data: data, msg: msg, success: success, code: 200);
  }

  // POST rider/v1/auth/login  {identifier, password, device_name}
  Future<ServerResponse> login(String phone, String password) {
    return _demo({
      'token': 'demo-token-${DateTime.now().millisecondsSinceEpoch}',
      'rider': {
        'fullName': 'Kayode Adebayo',
        'phone': phone,
        'email': 'kayode@example.com',
        'riderId': 'BDR-2048',
        'riderType': RiderType.fleet.name,
      },
    }, msg: 'Welcome back');
  }

  // POST rider/v1/auth/register
  Future<ServerResponse> register(Map<String, dynamic> payload) {
    return _demo({
      'token': 'demo-token-${DateTime.now().millisecondsSinceEpoch}',
      'rider': payload,
    }, msg: 'Account created');
  }

  // POST rider/v1/auth/password/forgot  {identifier}
  Future<ServerResponse> forgotPassword(String identifier) {
    return _demo({'identifier': identifier}, msg: 'Reset code sent');
  }

  // POST rider/v1/auth/otp/verify  {identifier, code}
  Future<ServerResponse> verifyResetCode(String identifier, String code) {
    return _demo({'reset_token': 'demo-reset-token'}, msg: 'Code verified');
  }

  // POST rider/v1/auth/password/reset  {reset_token, new_password}
  Future<ServerResponse> resetPassword(String resetToken, String password) {
    return _demo({}, msg: 'Password updated');
  }

  // POST rider/v1/onboarding/fleet/verify  {code}
  Future<ServerResponse> verifyFleetCode(String code) {
    return _demo({
      'name': 'Samuel Adeyemi',
      'riderId': 'BDR-2048',
      'phone': '080••••••482',
      'riderType': RiderType.fleet.label,
      'status': 'Active',
      'motorcycle': 'Honda CB125 · ABC-123XY',
    }, msg: 'Rider code verified');
  }

  // POST rider/v1/onboarding/application  {profile, motorcycle, documents}
  Future<ServerResponse> submitApplication(Map<String, dynamic> payload) {
    return _demo({'status': 'pending_review'}, msg: 'Request submitted');
  }

  // GET rider/v1/onboarding/application
  Future<ServerResponse> getApplicationStatus() {
    return _demo({'status': 'approved'}, msg: 'Application approved');
  }

  // POST rider/v1/auth/logout
  Future<ServerResponse> logout(String token) {
    return _demo({}, msg: 'Logged out');
  }
}
