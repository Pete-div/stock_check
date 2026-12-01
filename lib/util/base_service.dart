import 'dart:io' show SocketException, HttpException;
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:stock_check/_lib.dart';

abstract class BaseService {
  final http.Client client = http.Client();
  final Dio dioClient = Dio();
  final Logger logger = Logger('BaseService');

  Future<ServerResponse> getRequest(
    String path, {
    String? token,
    Map<String, dynamic>? queryParameters,
    String label = 'Get Request',
  }) async {
    final uri = Uri.parse('$appBaseUrl$path').replace(
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    return requestWrapper(
      () => client.get(uri, headers: getHeaders(token)),
      label,
    );
  }

  Future<ServerResponse> postRequest(
    String path, {
    String? token,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    String? idempotencyKey,
    String label = 'Post Request',
  }) async {
    final uri = Uri.parse('$appBaseUrl$path').replace(
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );

    return requestWrapper(
      () => client.post(
        uri,
        body: body == null ? null : jsonEncode(body),
        headers: getHeaders(token, idempotencyKey: idempotencyKey),
      ),
      label,
    );
  }

  Future<ServerResponse> patchRequest(
    String path, {
    String? token,
    Map<String, dynamic>? body,
    String label = 'Update Request',
  }) async {
    return requestWrapper(
      () => client.patch(
        Uri.parse('$appBaseUrl$path'),
        body: body == null ? null : jsonEncode(body),
        headers: getHeaders(token),
      ),
      label,
    );
  }

  Future<ServerResponse> deleteRequest(
    String path, {
    String? token,
    Map<String, dynamic>? body,
    String label = 'Delete Request',
  }) async {
    return requestWrapper(
      () => client.delete(
        Uri.parse('$appBaseUrl$path'),
        body: body == null ? null : jsonEncode(body),
        headers: getHeaders(token),
      ),
      label,
    );
  }

  Future<ServerResponse> requestWrapper(
    Future<http.Response> Function() requestFunc,
    String logMessage, {
    bool? printData = false,
  }) async {
    try {
      final response = await requestFunc().timeout(const Duration(minutes: 2));

      final body = response.body.trim();
      final data = body.isEmpty ? null : jsonDecode(body);
      final map = data is Map ? data : const {};

      log(logMessage);
      if (printData == true) log('$data');

      final httpOk = response.statusCode >= 200 && response.statusCode < 300;
      final rawStatus = map['status'];
      // Some endpoints wrap results in {status/success, data, message};
      // others (e.g. dividends) return the payload directly. Only check the
      // flag when the body has one.
      final hasFlag =
          map.containsKey('success') ||
          rawStatus is bool ||
          (rawStatus is String &&
              const [
                'success',
                'error',
                'failed',
                'fail',
              ].contains(rawStatus.toLowerCase()));
      final flagOk =
          rawStatus == true ||
          map['success'] == true ||
          rawStatus?.toString().toLowerCase() == 'success';

      return ServerResponse(
        data: map['data'] ?? data,
        msg:
            map['message']?.toString() ??
            map['msg']?.toString() ??
            map['title']?.toString() ??
            (httpOk ? '' : 'Request failed (${response.statusCode})'),
        success: httpOk && (!hasFlag || flagOk),
        code: response.statusCode,
        errorCode: ServerResponse.errorCodeFrom(data),
      );
    } on SocketException catch (e) {
      logger.severe('$logMessage: No internet connection', e);
      throw ErrorResponse("No internet connection");
    } on HttpException catch (e) {
      logger.severe('$logMessage: Service not currently available', e);
      throw ErrorResponse("Service not currently available");
    } on TimeoutException catch (e) {
      logger.severe('$logMessage: Poor internet connection or timeout', e);
      throw ErrorResponse("Poor internet connection");
    } on http.ClientException catch (e) {
      // On the web a refused connection or blocked CORS request lands here.
      logger.severe('$logMessage: Could not reach the server', e);
      throw ErrorResponse("Could not reach the server. Try again");
    } on FormatException catch (e) {
      logger.severe('$logMessage: Response was not JSON', e);
      throw ErrorResponse("Unexpected response from the server");
    } catch (e) {
      log('the error looger: $e');
      logger.severe('$logMessage: Something went wrong', e);
      throw ErrorResponse("Something went wrong. Try again");
    }
  }

  Future<ServerResponse> dioRequestWrapper(
    Future<Response> Function() requestFunc,
    String logMessage,
  ) async {
    try {
      final response = await requestFunc().timeout(const Duration(minutes: 2));

      // Ensure response is a map
      dynamic rawData = response.data;
      if (rawData is String) {
        try {
          rawData = jsonDecode(rawData); // convert string response to Map
        } catch (e) {
          log("Failed to decode response string: $rawData");
        }
      }

      final data = rawData is Map<String, dynamic> ? rawData : {};

      final isSuccess =
          data['success'] == true ||
          data['status']?.toString().toLowerCase() == 'success';

      log(logMessage);
      log('$data');

      return ServerResponse(
        data: data['data'] ?? data,
        msg: data['msg']?.toString() ?? data['message']?.toString() ?? '',
        success: isSuccess,
        code: response.statusCode,
        errorCode: ServerResponse.errorCodeFrom(data),
      );
    } on SocketException catch (e) {
      logger.severe('$logMessage: No internet connection', e);
      throw ErrorResponse("No internet connection");
    } on HttpException catch (e) {
      logger.severe('$logMessage: Service not currently available', e);
      throw ErrorResponse("Service not currently available");
    } on TimeoutException catch (e) {
      logger.severe('$logMessage: Poor internet connection or timeout', e);
      throw ErrorResponse("Poor internet connection");
    } catch (e) {
      log('the error: $e');
      logger.severe('$logMessage: Something went wrong', e);
      throw ErrorResponse("Something went wrong. Try again");
    }
  }

  Map<String, String> getHeaders(
    String? token, {
    String? contentType,
    String? idempotencyKey,
  }) {
    return {
      'Content-Type': contentType ?? 'application/json',
      if (token != null) 'Authorization': "Bearer $token",
      if (idempotencyKey != null && idempotencyKey.isNotEmpty)
        'Idempotency-Key': idempotencyKey,
    };
  }

  // For Dio, you might want to set default options or headers like this
  void setDioHeaders(String? token, {String? contentType}) {
    dioClient.options.headers = {
      'Content-Type': contentType ?? 'application/json',
      if (token != null) 'Authorization': "Bearer $token",
    };
  }

  void dispose() {
    client.close();
    dioClient.close(); // Properly close Dio client
  }
}
