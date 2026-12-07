import 'package:flutter/widgets.dart';

/// Non-web builds never show AdSense; AdMob is used there instead.
class WebBannerAd extends StatelessWidget {
  const WebBannerAd({
    super.key,
    required this.client,
    required this.slot,
    required this.width,
    required this.height,
  });

  final String client;
  final String slot;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
