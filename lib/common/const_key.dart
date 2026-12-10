import 'package:flutter/foundation.dart';

final bool isStagging = kDebugMode;

final String appBaseUrl = isStagging
    ? 'https://stock-check-backend.onrender.com/api/'
    : 'https://stock-check-backend.onrender.com/api/';
// http://localhost:5162/api/
class ApiPaths {
  static const home = 'home';

  static const dividends = 'dividends';
  static const login = 'auth/login';
  static const register = 'auth/register';
  static const forgotPassword = 'auth/password/forgot';
  static const verifyResetCode = 'auth/password/verify';
  static const resetPassword = 'auth/password/reset';
  static const logout = 'auth/logout';
  static const webVapidKey =
      'BJxh2pkPZIegwEn1rjVWKeRsPz2tRGs04QFUTvPiS4pHjo9vkV2bFs9d38TBA-wf0AtuqYbVYIdwqtRkPhq10b0';
  // Push notifications
  static const devices = 'devices';
  static const devicesUnregister = 'devices/unregister';
  static const devicesUnlink = 'devices/unlink';
}
