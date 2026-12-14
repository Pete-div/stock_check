import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:stock_check/_lib.dart';
import 'package:stock_check/firebase_options.dart';

/// Push messaging and AdMob only have Android/iOS implementations here.
bool get _isMobile =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

void main() async {
  // Clean web URLs (/dividends, not /#/dividends). Needs the hosting rewrite
  // of every path to index.html, which firebase.json has.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  setUpLocator();

  var firebaseReady = false;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  if (_isMobile) {
    // Must be registered before runApp so messages arriving while the app is
    // terminated are handled.
    if (firebaseReady) {
      FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
    }
    unawaited(MobileAds.instance.initialize());
  }

  runApp(ProviderScope(child: StockCheckApp(firebaseReady: firebaseReady)));
}

class StockCheckApp extends StatefulWidget {
  const StockCheckApp({super.key, this.firebaseReady = false});

  final bool firebaseReady;

  @override
  State<StockCheckApp> createState() => _StockCheckAppState();
}

class _StockCheckAppState extends State<StockCheckApp> {
  @override
  void initState() {
    super.initState();
    // Only re-registers if the user already enabled push; the snackbar on
    // Today / Dividends asks the first time.
    if (widget.firebaseReady) unawaited(FirebaseApi.instance.start());
  }

  @override
  Widget build(BuildContext context) {
    final easyLoading = EasyLoading.init();
    return OverlaySupport.global(
      child: MaterialApp.router(
        title: AppInfo.name,
        routerConfig: Routes.router,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) => _PhoneColumn(
          child: easyLoading(context, SplashGate(child: child!)),
        ),
      ),
    );
  }
}

/// On a phone the app fills the screen. On a laptop or tablet browser it is
/// shown as a centred phone-width column until a wide layout is designed.
class _PhoneColumn extends StatelessWidget {
  const _PhoneColumn({required this.child});

  final Widget child;
  static const _maxWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= _maxWidth) return child;

    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF0C0F0E) : const Color(0xFFE3E7E5),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.5 : 0.08),
                  blurRadius: 40,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
