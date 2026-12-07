import 'package:flutter/foundation.dart';

final bool isStagging = kDebugMode;

final String appBaseUrl = isStagging
    ? 'http://localhost:5162/api/'
    : 'http://localhost:5162/api/';

class ApiPaths {
  static const home = 'home';

  static const dividends = 'dividends';
  static const login = 'auth/login';
  static const register = 'auth/register';
  static const forgotPassword = 'auth/password/forgot';
  static const verifyResetCode = 'auth/password/verify';
  static const resetPassword = 'auth/password/reset';
  static const logout = 'auth/logout';
}
