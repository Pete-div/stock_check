import 'package:stock_check/_lib.dart';

class Constant {
  static String assetImagePath = "assets/image/";
  static const String fontsFamily = "Lato";

  static double getPercentSize(double total, double percent) {
    return (percent * total) / 100;
  }

  /// Back, or to Today when the page was opened directly from a link.
  static void backToPrev(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.today);
    }
  }

  /// Opens [route] on top of the current page (back returns here).
  static void sendToNext(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    context.push(route, extra: arguments);
  }

  /// Switches to [route] as a fresh page with nothing to go back to.
  /// Use after login / logout.
  static void sendToAndClear(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    context.go(route, extra: arguments);
  }

  /// Replaces the current page with [route].
  static void sendToReplacementNext(
    BuildContext context,
    String route, {
    Object? arguments,
  }) {
    context.pushReplacement(route, extra: arguments);
  }

  static double getToolbarHeight(BuildContext context) {
    return MediaQuery.of(context).padding.top + kToolbarHeight;
  }

  static double getToolbarTopHeight(BuildContext context) {
    return MediaQuery.of(context).padding.top;
  }

  static void sendToScreen(Widget widget, BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => widget));
  }

  static void backToFinish(BuildContext context) => backToPrev(context);

  static void closeApp() {
    Future.delayed(const Duration(milliseconds: 1000), () {
      SystemChannels.platform.invokeMethod('SystemNavigator.pop');
    });
  }
}
