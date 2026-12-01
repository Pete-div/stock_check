import 'package:stock_check/_lib.dart';

/// Response of login and register: a session token and the user.
class AuthResponse {
  const AuthResponse({required this.token, required this.user});

  final String token;
  final UserModel user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    token: jsonText(json['token']),
    user: UserModel.fromJson(jsonMap(json['user'])),
  );
}

/// Response of verifying a reset code: a short-lived token for the new password.
class VerifyResetCodeResponse {
  const VerifyResetCodeResponse({required this.resetToken});

  final String resetToken;

  factory VerifyResetCodeResponse.fromJson(Map<String, dynamic> json) =>
      VerifyResetCodeResponse(resetToken: jsonText(json['resetToken']));
}
