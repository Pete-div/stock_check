import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

int _nextViewId = 0;
bool _scriptAdded = false;

/// Loads adsbygoogle.js once, the first time an ad is shown.
void _ensureAdSenseScript(String client) {
  if (_scriptAdded) return;
  _scriptAdded = true;
  // index.html already includes it (AdSense site verification).
  if (web.document.querySelector('script[src*="adsbygoogle.js"]') != null) {
    return;
  }
  final script = web.document.createElement('script') as web.HTMLScriptElement
    ..async = true
    ..crossOrigin = 'anonymous'
    ..src =
        'https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=$client';
  web.document.head!.append(script);
}

/// A fixed-size AdSense display unit embedded in the Flutter web page.
class WebBannerAd extends StatefulWidget {
  const WebBannerAd({
    super.key,
    required this.client,
    required this.slot,
    required this.width,
    required this.height,
  });

  /// Publisher id, e.g. `ca-pub-1234567890123456`.
  final String client;

  /// The ad unit's `data-ad-slot` from the AdSense dashboard.
  final String slot;
  final double width;
  final double height;

  @override
  State<WebBannerAd> createState() => _WebBannerAdState();
}

class _WebBannerAdState extends State<WebBannerAd> {
  late final String _viewType = 'adsense-banner-${_nextViewId++}';

  @override
  void initState() {
    super.initState();
    _ensureAdSenseScript(widget.client);

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      final w = '${widget.width.toInt()}px';
      final h = '${widget.height.toInt()}px';

      final ins = web.document.createElement('ins') as web.HTMLElement
        ..className = 'adsbygoogle'
        ..setAttribute('data-ad-client', widget.client)
        ..setAttribute('data-ad-slot', widget.slot);
      ins.style
        ..display = 'inline-block'
        ..width = w
        ..height = h;

      // Runs when the element is attached to the page, after the <ins>
      // exists, which is when AdSense needs to be asked to fill it.
      final push = web.document.createElement('script') as web.HTMLScriptElement
        ..text = '(adsbygoogle = window.adsbygoogle || []).push({});';

      final container = web.document.createElement('div') as web.HTMLDivElement;
      container.style
        ..width = w
        ..height = h;
      container
        ..append(ins)
        ..append(push);
      return container;
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: widget.height,
    child: HtmlElementView(viewType: _viewType),
  );
}
