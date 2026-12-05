import 'package:cash_compass/features/auth/presentation/bloc/auth_state.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';

  static const home = '/home';
  static const history = '/history';
  static const analytics = '/analytics';
  static const categories = '/categories';
  static const profile = '/profile';

  static const accounts = '/home/accounts';
  static const statementImport = '/history/import';
  static const quickAdd = '/history/quick-add';
  static const recurring = '/profile/recurring';
  static const goals = '/profile/goals';

  static String transaction(String tab, {int? id}) =>
      '/$tab/transaction/${id ?? 'new'}';

  static String recurringPayment({int? id}) => '$recurring/${id ?? 'new'}';
}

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
