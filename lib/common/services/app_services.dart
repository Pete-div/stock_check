import 'package:stock_check/_lib.dart';
import 'package:http/http.dart' as http;

class AppService extends BaseService {
  Future<ServerResponse> createFileUpload(
    String token,
    Map<String, dynamic> payload,
  ) async {
    return postRequest(
      'customer/v1/files/uploads',
      token: token,
      body: payload,
      label: 'Create File Upload',
    );
  }

  Future<ServerResponse> completeFileUpload(
    String id,
    String token,
    Map<String, dynamic> payload,
  ) async {
    return postRequest(
      'customer/v1/files/${Uri.encodeComponent(id)}/complete',
      token: token,
      body: payload,
      label: 'Complete File Upload',
    );
  }

  /// Sends the file's bytes to the storage link from [createFileUpload],
  /// using the method and headers that response asked for. Returns true when
  /// storage accepted them.
  Future<bool> uploadFileBytes(
    String url,
    List<int> bytes, {
    String method = 'PUT',
    Map<String, String> headers = const {},
    required String mimeType,
  }) async {
    final request = http.Request(method, Uri.parse(url))
      ..headers.addAll(headers)
      ..bodyBytes = bytes;
    // The link is signed for specific headers; only add a content type when
    // the server didn't name one.
    if (!headers.keys.any((key) => key.toLowerCase() == 'content-type')) {
      request.headers['content-type'] = mimeType;
    }

    final response = await client
        .send(request)
        .timeout(const Duration(minutes: 2));
    await response.stream.drain<void>();
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  Future<ServerResponse> getAppConfig() async {
    return getRequest('customer/v1/app-config', label: 'Get App Config');
  }

  Future<ServerResponse> sendAnalyticsEvents(
    String token,
    Map<String, dynamic> payload,
  ) async {
    return postRequest(
      'customer/v1/events/batch',
      token: token,
      body: payload,
      label: 'Send Analytics Events',
    );
  }
}
