import 'package:flutter/foundation.dart';
import 'package:stock_check/_lib.dart';

/// Every page has a URL, so any screen of the web app can be shared and
/// opened directly (e.g. https://stock-check-8c769.web.app/dividends).
///
/// Navigate with `context.go(Routes.x)` (switch to a page, e.g. a tab) or
/// `context.push(Routes.x)` (open on top, with back). The `Constant.sendTo*`
/// helpers wrap these.
class Routes {
  // Tabs (bottom bar). The tab bar stays visible on these.
  static const today = '/';
  static const companies = '/companies';
  static const calendar = '/calendar';
  static const learn = '/learn';
  static const search = '/search';

  // Full-screen pages, opened over the tabs (back returns to Today).
  static const dividends = '/dividends';
  static const signIn = '/auth/sign-in';
  static const signUp = '/auth/sign-up';
  static const forgotPassword = '/auth/forgot-password';
  static const verifyCode = '/auth/verify-code';
  static const createNewPassword = '/auth/new-password';
  static const passwordUpdated = '/auth/password-updated';

  /// Older names kept so existing code and links still work.
  static const splash = today;
  static const dashboard = today;

  /// Root navigator: full-screen pages, dialogs, and navigation from outside
  /// the widget tree (e.g. a notification tap).
  static final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Links shared before the switch to clean URLs looked like
  /// `/#/dividends`. Returns `/dividends` for those, else null.
  static final String? legacyHashLocation = () {
    if (!kIsWeb) return null;
    final fragment = Uri.base.fragment;
    return fragment.startsWith('/') && fragment != '/' ? fragment : null;
  }();

  static bool _legacyHandled = false;

  static final router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: today,
    redirect: (context, state) {
      if (!_legacyHandled) {
        _legacyHandled = true;
        if (legacyHashLocation != null && state.uri.path == today) {
          return legacyHashLocation;
        }
      }
      if (state.uri.path == '/dashboard' || state.uri.path == '/today') {
        return today;
      }
      return null;
    },
    // Unknown URL: show Today rather than an error page.
    onException: (_, _, router) => router.go(today),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => DashboardScreen(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: today,
                pageBuilder: _page((_) => const HomeScreen()),
                // Children use the root navigator so they cover the tab bar,
                // and opening one directly still has Today underneath for
                // back.
                routes: [
                  _full('dividends', (_) => const DividendsScreen()),
                  _full('auth/sign-in', (_) => const SignInScreen()),
                  _full('auth/sign-up', (_) => const SignUpScreen()),
                  _full(
                    'auth/forgot-password',
                    (_) => const ForgotPasswordScreen(),
                  ),
                  _full('auth/verify-code', (_) => const VerifyCodeScreen()),
                  _full(
                    'auth/new-password',
                    (_) => const CreateNewPasswordScreen(),
                  ),
                  _full(
                    'auth/password-updated',
                    (_) => const PasswordUpdatedScreen(),
                  ),
                ],
              ),
            ],
          ),
          _tab(companies, (_) => const CompaniesScreen()),
          _tab(calendar, (_) => const CalendarScreen()),
          _tab(learn, (_) => const LearnScreen()),
          _tab(search, (_) => const SearchScreen()),
        ],
      ),
    ],
  );

  static StatefulShellBranch _tab(
    String path,
    Widget Function(GoRouterState) build,
  ) => StatefulShellBranch(
    routes: [GoRoute(path: path, pageBuilder: _page(build))],
  );

  static GoRoute _full(String path, Widget Function(GoRouterState) build) =>
      GoRoute(
        path: path,
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) =>
            CupertinoPage(key: state.pageKey, child: build(state)),
      );

  /// Tabs switch without a slide.
  static Page<void> Function(BuildContext, GoRouterState) _page(
    Widget Function(GoRouterState) build,
  ) =>
      (_, state) => NoTransitionPage(key: state.pageKey, child: build(state));
}
