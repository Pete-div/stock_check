import 'package:stock_check/_lib.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setUpLocator();
  runApp(const ProviderScope(child: StockCheckApp()));
}

class StockCheckApp extends StatelessWidget {
  const StockCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    final easyLoading = EasyLoading.init();
    return OverlaySupport.global(
      child: MaterialApp(
        title: AppInfo.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        builder: (context, child) =>
            _PhoneColumn(child: easyLoading(context, child)),
        onGenerateRoute: Routes.onGenerateRoute,
        initialRoute: Routes.splash,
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
