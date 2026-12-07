import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:stock_check/_lib.dart';
import 'package:stock_check/util/ads/web_banner_ad.dart';

class AdHelper {
  // ---- Web (Google AdSense) ----
  // AdMob has no web support, so the web app uses AdSense. Fill these in
  // from adsense.google.com once the site is approved:
  //   client: Account > Account information > Publisher ID (add "ca-")
  //   slot:   Ads > By ad unit > Display ads (fixed size 320x50) > data-ad-slot
  static const adsenseClient = 'ca-pub-2377133348578305';
  static const adsenseBannerSlot = '';

  static bool get _isMobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get _webReady => kIsWeb && adsenseBannerSlot.isNotEmpty;

  /// Whether ad rows should be laid out at all. In a web debug build without
  /// a slot yet, a placeholder is shown so the placement can be checked.
  static bool get isSupported =>
      _isMobile || _webReady || (kIsWeb && kDebugMode);

  /// Debug builds use Google's official test units so tapping ads while
  /// developing can't get the AdMob account flagged.
  static String? get bannerAdUnitId {
    if (!_isMobile) return null;
    final android = defaultTargetPlatform == TargetPlatform.android;
    if (kDebugMode) {
      return android
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716';
    }
    return android
        ? 'ca-app-pub-2377133348578305/3433394143'
        : 'ca-app-pub-2377133348578305/5947042696';
  }
}

/// A standard 320x50 banner. Takes no space until an ad has loaded, so a
/// failed or unsupported ad leaves no gap in the layout.
class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({super.key, this.padding = EdgeInsets.zero});

  /// Applied around the banner only once it has loaded.
  final EdgeInsetsGeometry padding;

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    final unitId = AdHelper.bannerAdUnitId;
    if (unitId == null) return;

    _bannerAd = BannerAd(
      adUnitId: unitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) return;
          setState(() => _isLoaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAd = null;
          debugPrint('Banner failed: $error');
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return _buildWeb(context);

    final ad = _bannerAd;
    if (!_isLoaded || ad == null) return const SizedBox.shrink();

    return Padding(
      padding: widget.padding,
      child: Center(
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }

  Widget _buildWeb(BuildContext context) {
    const width = 320.0, height = 50.0;
    if (AdHelper._webReady) {
      return Padding(
        padding: widget.padding,
        child: const Center(
          child: WebBannerAd(
            client: AdHelper.adsenseClient,
            slot: AdHelper.adsenseBannerSlot,
            width: width,
            height: height,
          ),
        ),
      );
    }
    if (!kDebugMode) return const SizedBox.shrink();

    // Debug-only stand-in until an AdSense slot is configured.
    return Padding(
      padding: widget.padding,
      child: Center(
        child: Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'Ad (set AdHelper.adsenseBannerSlot)',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
