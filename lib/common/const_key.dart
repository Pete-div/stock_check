import 'package:flutter/foundation.dart';

final bool isStagging = kDebugMode;

final String appBaseUrl = isStagging
    ? 'http://localhost:5162/api/'
    : 'http://localhost:5162/api/';

/// Endpoint paths, relative to [appBaseUrl].
class ApiPaths {
  /// GET – everything the Today screen needs (bearer token adds "Your companies").
  static const home = 'home';

  /// GET – dividend calendar: open, to-be-paid and paid dividends with counts.
  static const dividends = 'dividends';

  static const login = 'auth/login';
  static const register = 'auth/register';
  static const forgotPassword = 'auth/password/forgot';
  static const verifyResetCode = 'auth/password/verify';
  static const resetPassword = 'auth/password/reset';
  static const logout = 'auth/logout';
}
