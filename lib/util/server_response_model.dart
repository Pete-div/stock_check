class ServerResponse {
  final Object? data;
  final String msg;
  final bool success;
  final int? code;

  /// Machine-readable code from the API's `error.code`, e.g.
  /// `PHONE_NOT_VERIFIED`. Null on success.
  final String? errorCode;

  ServerResponse({
    required this.data,
    required this.success,
    required this.msg,
    this.code,
    this.errorCode,
  });

  static const phoneNotVerifiedCode = 'PHONE_NOT_VERIFIED';

  bool get isPhoneNotVerified => errorCode == phoneNotVerifiedCode;

  static String? errorCodeFrom(Object? json) {
    final error = json is Map ? json['error'] : null;
    return error is Map ? error['code']?.toString() : null;
  }

  factory ServerResponse.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'];

    final isSuccess =
        rawStatus == true ||
        json['success'] == true ||
        (rawStatus is String && rawStatus.trim().toLowerCase() == 'success');

    return ServerResponse(
      data: json['data'],
      success: isSuccess,
      msg: json['message']?.toString() ?? json['msg']?.toString() ?? '',
      code: json['code'] is int
          ? json['code']
          : int.tryParse(json['code']?.toString() ?? ''),
      errorCode: errorCodeFrom(json),
    );
  }
}

class VerificationResponse {
  final dynamic status;
  final String message;
  final dynamic data;

  VerificationResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory VerificationResponse.fromJson(Map<String, dynamic> json) {
    return VerificationResponse(
      status: json['status'],
      message: json['message']?.toString() ?? '',
      data: json['data'],
    );
  }

  bool get isSuccess =>
      status == true ||
      (status is String && status.toString().trim().toLowerCase() == 'success');
}

class ServerDataArrayResponse {
  final List data;
  final String msg;
  final bool success;
  final int? code;

  ServerDataArrayResponse({
    required this.data,
    required this.success,
    required this.msg,
    this.code,
  });

  factory ServerDataArrayResponse.fromJson(Map<String, dynamic> json) {
    final rawStatus = json['status'];

    return ServerDataArrayResponse(
      data: json['data'] is List ? json['data'] as List : [],
      success:
          rawStatus == true ||
          json['success'] == true ||
          (rawStatus is String && rawStatus.trim().toLowerCase() == 'success'),
      msg: json['message']?.toString() ?? json['msg']?.toString() ?? '',
      code: json['code'] is int
          ? json['code']
          : int.tryParse(json['code']?.toString() ?? ''),
    );
  }
}
