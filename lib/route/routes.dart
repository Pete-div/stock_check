import 'package:stock_check/_lib.dart';

/// Named routes. Push with `Constant.sendToNext(context, Routes.signIn)`.
class Routes {
  static const splash = '/';
  static const dashboard = '/dashboard';
  static const dividends = '/dividends';

  static const signIn = '/auth/sign-in';
  static const signUp = '/auth/sign-up';
  static const forgotPassword = '/auth/forgot-password';
  static const verifyCode = '/auth/verify-code';
  static const createNewPassword = '/auth/new-password';
  static const passwordUpdated = '/auth/password-updated';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final Widget? page = switch (settings.name) {
      splash => const SplashScreen(),
      dashboard => const DashboardScreen(),
      dividends => const DividendsScreen(),
      signIn => const SignInScreen(),
      signUp => const SignUpScreen(),
      forgotPassword => const ForgotPasswordScreen(),
      verifyCode => const VerifyCodeScreen(),
      createNewPassword => const CreateNewPasswordScreen(),
      passwordUpdated => const PasswordUpdatedScreen(),
      _ => null,
    };
    if (page == null) return null;
    return CupertinoPageRoute(settings: settings, builder: (_) => page);
  }
}
