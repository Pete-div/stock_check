import 'package:flutter/foundation.dart';
import 'package:stock_check/_lib.dart';

/// Shows the splash over the app on launch, then fades it away. It is a
/// layer, not a route, so it never changes the page underneath: a shared
/// link (e.g. /dividends) opens straight to that page with no splash, and
/// the home page loads its data while the splash plays.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});

  final Widget child;

  static final _done = Completer<void>();

  /// Completes when the splash has gone (immediately if it wasn't shown).
  /// Wait on this before showing anything the splash would cover.
  static Future<void> get finished => _done.future;

  /// Only on the home page: anywhere else the user came from a link.
  static bool get _shouldShow {
    if (!kIsWeb) return true;
    final path = Uri.base.path;
    return (path.isEmpty || path == '/') && Routes.legacyHashLocation == null;
  }

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late bool _showing = SplashGate._shouldShow;
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void initState() {
    super.initState();
    if (!_showing) _finish();
  }

  void _finish() {
    if (!SplashGate._done.isCompleted) SplashGate._done.complete();
  }

  Future<void> _dismiss() async {
    await _exit.forward();
    if (!mounted) return;
    setState(() => _showing = false);
    _finish();
  }

  @override
  void dispose() {
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_showing) return widget.child;
    final curved = CurvedAnimation(parent: _exit, curve: Curves.easeOutCubic);
    return Stack(
      fit: StackFit.expand,
      children: [
        ScaleTransition(
          scale: Tween(begin: 1.04, end: 1.0).animate(curved),
          child: widget.child,
        ),
        FadeTransition(
          opacity: ReverseAnimation(curved),
          child: SplashScreen(onDone: _dismiss),
        ),
      ],
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..forward();

  Timer? _timer;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2600), _goHome);
  }

  void _goHome() {
    if (_left || !mounted) return;
    _left = true;
    _timer?.cancel();
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _interval(
    double begin,
    double end, [
    Curve curve = Curves.easeOut,
  ]) => CurvedAnimation(
    parent: _controller,
    curve: Interval(begin, end, curve: curve),
  );

  @override
  Widget build(BuildContext context) {
    final logoScale = Tween(
      begin: 0.6,
      end: 1.0,
    ).animate(_interval(0, 0.45, Curves.easeOutBack));
    final logoFade = _interval(0, 0.3);
    final bars = _interval(0.2, 0.85);
    final textFade = _interval(0.45, 0.8);
    final footerFade = _interval(0.7, 1);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: GestureDetector(
          onTap: _goHome,
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0E8F5B),
                  AppColors.brand,
                  AppColors.brandDeep,
                ],
                stops: [0, 0.45, 1],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Soft light behind the logo.
                Positioned.fill(
                  child: FadeTransition(
                    opacity: logoFade,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(0, -0.2),
                          radius: 0.75,
                          colors: [Color(0x403DD68C), Color(0x003DD68C)],
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      const Spacer(flex: 5),
                      FadeTransition(
                        opacity: logoFade,
                        child: ScaleTransition(
                          scale: logoScale,
                          child: AnimatedBuilder(
                            animation: bars,
                            builder: (_, _) =>
                                LogoMark(size: 104, progress: bars.value),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeTransition(
                        opacity: textFade,
                        child: SlideTransition(
                          position: Tween(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(textFade),
                          child: const Column(
                            children: [
                              Text(
                                AppInfo.name,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                AppInfo.tagline,
                                style: TextStyle(
                                  color: Color(0xCCFFFFFF),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(flex: 6),
                      FadeTransition(
                        opacity: footerFade,
                        child: const Padding(
                          padding: EdgeInsets.only(bottom: 24),
                          child: Column(
                            children: [
                              SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xB3FFFFFF),
                                ),
                              ),
                              SizedBox(height: 18),
                              Text(
                                'Built on public NGX filings',
                                style: TextStyle(
                                  color: Color(0xB3FFFFFF),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                AppInfo.disclaimer,
                                style: TextStyle(
                                  color: Color(0x80FFFFFF),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
