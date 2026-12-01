import 'package:stock_check/_lib.dart';

String defaultLoadingMessage = 'Loading, Please wait ...';

class BaseViewModel extends ChangeNotifier {
  String _userToken = '';
  String get userToken => _userToken;

  UserModel? _user;
  UserModel? get user => _user;

  void setUserToken(String token) {
    _userToken = token;
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }

  Future<bool> performAPIAction({
    required Future<ServerResponse> Function() action,
    bool showSuccessToast = false,
    bool showErrorToast = false,
    bool showLoader = false,
    bool showExceptionToast = false,
    String? loadingMessage,
  }) async {
    try {
      if (showLoader) {
        AppLoaderUtil.showSecondaryLoading(
          loadingMessage ?? defaultLoadingMessage,
        );
      }

      var response = await action();

      if (showLoader) {
        AppLoaderUtil.dismiss();
      }

      if (response.success) {
        if (showSuccessToast) {
          NotificationUtil.toast(response.msg.toString());
        }
      } else {
        if (showErrorToast) {
          NotificationUtil.toast(
            response.msg.toString(),
            type: ToastType.error,
          );
        }
      }

      return response.success;
    } catch (e, stack) {
      log('THE ERROR: $e');
      log('the $stack');
      if (showLoader) {
        AppLoaderUtil.dismiss();
      }
      var error = "An error occurred";
      if (e is ErrorResponse) {
        error = e.message;
      }

      if (showExceptionToast) {
        NotificationUtil.toast(error.toString(), type: ToastType.error);
      } else if (showErrorToast) {
        NotificationUtil.toast(error.toString(), type: ToastType.error);
      }

      return false;
    }
  }

  Future<ServerResponse?> performAPIAction2({
    required Future<ServerResponse> Function() action,
    bool showSuccessToast = true,
    bool showErrorToast = true,
    bool showLoader = true,
    bool? showExceptionToast,
    String? loadingMessage,
  }) async {
    try {
      if (showLoader) {
        AppLoaderUtil.showSecondaryLoading(
          loadingMessage ?? defaultLoadingMessage,
        );
      }

      final response = await action();

      if (response.success) {
        if (showSuccessToast) {
          NotificationUtil.toast(
            response.msg.toString(),
            type: ToastType.success,
          );
        }
      } else {
        final message = response.msg.toString();

        final isSessionError =
            message.toLowerCase().contains('your session has expired') ||
            message.toLowerCase().contains('token is invalid');

        if (!isSessionError && showErrorToast) {
          NotificationUtil.toast(message, type: ToastType.error);
        }
      }

      return response;
    } catch (e, stack) {
      log('error: $e');
      log('❌ API Action Error: $e');
      log('📄 Stack trace:\n$stack');

      var error = 'An error occurred';

      if (e is ErrorResponse) {
        error = e.message;
      }

      final isSessionError =
          error.toLowerCase().contains('your session has expired') ||
          error.toLowerCase().contains('token is invalid');

      if (!isSessionError && (showExceptionToast ?? false || showErrorToast)) {
        NotificationUtil.toast(error, type: ToastType.error);
      }

      return null;
    } finally {
      if (showLoader) {
        AppLoaderUtil.dismiss();
      }
    }
  }
}
