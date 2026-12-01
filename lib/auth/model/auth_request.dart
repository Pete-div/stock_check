/// Request bodies for the auth endpoints in [ApiPaths].
class LoginRequest {
  const LoginRequest({
    required this.email,
    required this.password,
    this.deviceName,
  });

  final String email;
  final String password;
  final String? deviceName;

  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
    if (deviceName != null) 'deviceName': deviceName,
  };
}

class RegisterRequest {
  const RegisterRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String password;

  Map<String, dynamic> toJson() => {
    'firstName': firstName.trim(),
    'lastName': lastName.trim(),
    'email': email.trim(),
    'phoneNumber': phoneNumber.trim(),
    'password': password,
  };
}

class ForgotPasswordRequest {
  const ForgotPasswordRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => {'email': email.trim()};
}

class VerifyResetCodeRequest {
  const VerifyResetCodeRequest({required this.email, required this.code});

  final String email;
  final String code;

  Map<String, dynamic> toJson() => {'email': email.trim(), 'code': code.trim()};
}

class ResetPasswordRequest {
  const ResetPasswordRequest({
    required this.resetToken,
    required this.newPassword,
  });

  final String resetToken;
  final String newPassword;

  Map<String, dynamic> toJson() => {
    'resetToken': resetToken,
    'newPassword': newPassword,
  };
}
