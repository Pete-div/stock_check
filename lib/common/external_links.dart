import 'package:url_launcher/url_launcher.dart';

/// One template per destination, so a changed URL is fixed in one place
/// (see PRD "How link-outs work"). Verify these before launch and add them to
/// the weekly link checker; deep-link terms are still an open question.
class ExternalLinks {
  static const marketSummary = 'https://ngxgroup.com/exchange/data/';
  static const equitiesPriceList =
      'https://ngxgroup.com/exchange/data/equities-price-list/';
  static const priceHistory = 'https://afx.kwayisi.org/ngx/{ticker}.html';

  static String forTicker(String template, String ticker) =>
      template.replaceAll('{ticker}', ticker.toLowerCase());

  /// Opens another site in a new tab. The app never frames or copies it.
  static Future<bool> open(String url) => launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
    webOnlyWindowName: '_blank',
  );
}
