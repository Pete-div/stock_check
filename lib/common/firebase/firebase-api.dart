import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stock_check/_lib.dart';

/// Runs in its own isolate when a message arrives while the app is in the
/// background or terminated. Must stay top-level.
@pragma('vm:entry-point')
Future<void> handleBackgroundMessage(RemoteMessage message) async {}

/// Push notifications: asks the user (via a snackbar) before requesting
/// permission, then keeps this device's token registered with the API.
class FirebaseApi {
  FirebaseApi._();
  static final FirebaseApi instance = FirebaseApi._();

  static const _optInKey = 'push_opt_in';

  final _deviceService = DeviceService();
  final _localNotifications = FlutterLocalNotificationsPlugin();
  final _androidChannel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'Dividend and filing alerts',
    importance: Importance.high,
  );

  bool _listening = false;
  String? _token;

  /// Push works on Android, iOS and web, and only once Firebase is up.
  bool get isSupported =>
      Firebase.apps.isNotEmpty &&
      (kIsWeb ||
          defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> get isEnabled async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_optInKey) ?? false;
  }

  Future<void> start() async {
    if (!isSupported || !await isEnabled) return;
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    if (!_granted(settings.authorizationStatus)) {
      // Turned off in system/browser settings since; ask again on next visit.
      await _setEnabled(false);
      return;
    }
    await _startListening();
    await register();
  }

  Future<void> promptIfNeeded(
    BuildContext context, {
    double bottomMargin = 16,
  }) async {
    if (!isSupported || await isEnabled) return;
    // Don't show it underneath the launch splash.
    await SplashGate.finished;
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
        duration: const Duration(seconds: 8),
        content: const Text(
          'Get alerts for new dividends and filings? Turn on notifications.',
        ),
        action: SnackBarAction(
          label: 'Enable',
          // No await before requestPermission: browsers only allow the
          // permission prompt directly inside a tap.
          onPressed: () => _enable(messenger),
        ),
      ),
    );
  }

  Future<void> _enable(ScaffoldMessengerState messenger) async {
    final settings = await FirebaseMessaging.instance.requestPermission();
    if (!_granted(settings.authorizationStatus)) {
      messenger.showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'Notifications are blocked. You can allow them in your '
            'device or browser settings.',
          ),
        ),
      );
      return;
    }
    await _setEnabled(true);
    await _startListening();
    final ok = await register();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          ok
              ? 'Notifications are on.'
              : 'Notifications are on, but we could not reach the server. '
                    "We'll try again next time.",
        ),
      ),
    );
  }

  Future<bool> register() async {
    if (!isSupported || !await isEnabled) return false;
    try {
      final token = await _getToken();
      if (token == null) return false;
      final res = await _deviceService.register(
        token: token,
        platform: _platform,
        deviceName: await _deviceName(),
        authToken: await _authToken(),
      );
      return res.success;
    } catch (e) {
      debugPrint('Device register failed: $e');
      return false;
    }
  }

  /// On logout, before the auth token is cleared.
  Future<void> unlink({String? authToken}) async {
    if (!isSupported || !await isEnabled) return;
    try {
      final token = await _getToken();
      if (token == null) return;
      await _deviceService.unlink(token, authToken: authToken);
    } catch (e) {
      debugPrint('Device unlink failed: $e');
    }
  }

  /// Turns push off for this device entirely.
  Future<void> disable() async {
    try {
      final token = await _getToken();
      if (token != null) {
        await _deviceService.unregister(token, authToken: await _authToken());
      }
    } catch (e) {
      debugPrint('Device unregister failed: $e');
    }
    await _setEnabled(false);
  }

  bool _granted(AuthorizationStatus s) =>
      s == AuthorizationStatus.authorized ||
      s == AuthorizationStatus.provisional;

  Future<void> _setEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_optInKey, value);
  }

  Future<String?> _getToken() async {
    _token ??= await FirebaseMessaging.instance.getToken(
      vapidKey: kIsWeb && ApiPaths.webVapidKey.isNotEmpty
          ? ApiPaths.webVapidKey
          : null,
    );
    return _token;
  }

  Future<String?> _authToken() async {
    final t = await UserSharedPreference.getSavedToken();
    return t == null || t.isEmpty ? null : t;
  }

  String get _platform {
    if (kIsWeb) return 'Web';
    return defaultTargetPlatform == TargetPlatform.iOS ? 'iOS' : 'Android';
  }

  Future<String> _deviceName() async {
    try {
      final info = DeviceInfoPlugin();
      if (kIsWeb) {
        final web = await info.webBrowserInfo;
        return '${web.browserName.name} (${web.platform ?? 'web'})';
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = await info.iosInfo;
        return ios.utsname.machine;
      }
      final android = await info.androidInfo;
      return '${android.manufacturer} ${android.model}';
    } catch (_) {
      return _platform;
    }
  }

  /// Token refresh + showing messages that arrive while the app is open.
  Future<void> _startListening() async {
    if (_listening) return;
    _listening = true;

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _token = token;
      register();
    });

    if (kIsWeb) {
      // Browsers don't show pushes for the focused tab; show one in-app.
      FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (n == null) return;
        showSimpleNotification(
          Text(n.title ?? ''),
          subtitle: n.body == null ? null : Text(n.body!),
          duration: const Duration(seconds: 5),
        );
      });
      return;
    }

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          sound: true,
          badge: true,
        );

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _localNotifications.initialize(settings);
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);

    // iOS shows foreground pushes itself (options above); Android needs a
    // local notification.
    if (defaultTargetPlatform != TargetPlatform.android) return;
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      _localNotifications.show(
        n.hashCode,
        n.title,
        n.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            icon: '@mipmap/ic_launcher',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    });
  }
}
