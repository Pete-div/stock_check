import 'package:stock_check/_lib.dart';

/// Push-notification device registration (`/api/devices`).
class DeviceService extends BaseService {
  /// Register this phone/browser for push. Call on app start and whenever
  /// Firebase gives a new token. With [authToken] the device is also linked
  /// to the signed-in user for personal alerts.
  Future<ServerResponse> register({
    required String token,
    required String platform,
    required String deviceName,
    String? authToken,
  }) => postRequest(
    ApiPaths.devices,
    token: authToken,
    body: {'token': token, 'platform': platform, 'deviceName': deviceName},
    label: 'Register Device',
  );

  /// Stop sending pushes to this device.
  Future<ServerResponse> unregister(String token, {String? authToken}) =>
      postRequest(
        ApiPaths.devicesUnregister,
        token: authToken,
        body: {'token': token},
        label: 'Unregister Device',
      );

  /// On logout: the device keeps broadcasts but not the user's own alerts.
  Future<ServerResponse> unlink(String token, {String? authToken}) =>
      postRequest(
        ApiPaths.devicesUnlink,
        token: authToken,
        body: {'token': token},
        label: 'Unlink Device',
      );
}
