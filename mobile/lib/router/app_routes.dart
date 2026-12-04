import 'package:cash_compass/features/auth/bloc/auth_state.dart';

/// Every address in the app, in one place.
///
/// The five tabs are top-level paths. A screen opened from a tab is a child
/// path of that tab (`/home/accounts`), so it keeps the tab's Blocs and the
/// back button returns to the tab.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';

  // Tabs
  static const home = '/home';
  static const history = '/history';
  static const analytics = '/analytics';
  static const categories = '/categories';
  static const profile = '/profile';

  // Screens inside tabs
  static const accounts = '/home/accounts';
  static const recurring = '/profile/recurring';
  static const goals = '/profile/goals';

  /// The transaction form inside the Home or the History tab.
  /// [id] null opens an empty form: `/history/transaction/new`.
  static String transaction(String tab, {int? id}) =>
      '/$tab/transaction/${id ?? 'new'}';

  /// The regular payment form: `/profile/recurring/new` or `/profile/recurring/7`.
  static String recurringPayment({int? id}) => '$recurring/${id ?? 'new'}';
}

/// Where to send the user before showing [location], or null to stay.
///
/// - while the saved token is being checked, show the splash screen;
/// - without a login, only the login screen is allowed;
/// - after a login, the login and splash screens lead to Home.
String? authRedirect(AuthStatus status, String location) {
  switch (status) {
    case AuthStatus.unknown:
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthStatus.unauthenticated:
      return location == AppRoutes.login ? null : AppRoutes.login;
    case AuthStatus.authenticated:
      return location == AppRoutes.login || location == AppRoutes.splash
          ? AppRoutes.home
          : null;
  }
}
