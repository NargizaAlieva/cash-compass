import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/auth/presentation/pages/auth_screen.dart';
import 'package:cash_compass/router/app_router.dart';
import 'package:cash_compass/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  group('authRedirect', () {
    test('while the token is checked, everything shows the splash screen', () {
      expect(
        authRedirect(AuthStatus.unknown, AppRoutes.home),
        AppRoutes.splash,
      );
      expect(authRedirect(AuthStatus.unknown, AppRoutes.splash), isNull);
    });

    test('without a login, every screen leads to the login screen', () {
      expect(
        authRedirect(AuthStatus.unauthenticated, AppRoutes.home),
        AppRoutes.login,
      );
      expect(
        authRedirect(AuthStatus.unauthenticated, '/history/transaction/5'),
        AppRoutes.login,
      );
      expect(authRedirect(AuthStatus.unauthenticated, AppRoutes.login), isNull);
    });

    test(
      'after a login, login and splash lead to Home, other screens stay',
      () {
        expect(
          authRedirect(AuthStatus.authenticated, AppRoutes.login),
          AppRoutes.home,
        );
        expect(
          authRedirect(AuthStatus.authenticated, AppRoutes.splash),
          AppRoutes.home,
        );
        expect(authRedirect(AuthStatus.authenticated, AppRoutes.goals), isNull);
      },
    );
  });

  group('AppRoutes', () {
    test('the transaction form lives inside the current tab', () {
      expect(AppRoutes.transaction('home'), '/home/transaction/new');
      expect(
        AppRoutes.transaction('history', id: 42),
        '/history/transaction/42',
      );
    });

    test('the regular payment form has new and an id', () {
      expect(AppRoutes.recurringPayment(), '/profile/recurring/new');
      expect(AppRoutes.recurringPayment(id: 7), '/profile/recurring/7');
    });
  });

  group('router', () {
    late MockAuthBloc authBloc;

    setUp(() => authBloc = MockAuthBloc());

    Widget app() => BlocProvider<AuthBloc>.value(
      value: authBloc,
      child: MaterialApp.router(routerConfig: createRouter(authBloc)),
    );

    testWidgets('shows a spinner while the session is checked', (tester) async {
      when(() => authBloc.state).thenReturn(const AuthState.unknown());

      await tester.pumpWidget(app());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(AuthScreen), findsNothing);
    });

    testWidgets('opens the login screen when nobody is logged in', (
      tester,
    ) async {
      whenListen(
        authBloc,
        Stream.fromIterable([const AuthState.unauthenticated()]),
        initialState: const AuthState.unknown(),
      );

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);
    });
  });
}
