import 'dart:async';

import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/accounts/presentation/pages/accounts_screen.dart';
import 'package:cash_compass/features/analytics/presentation/pages/analytics_screen.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/pages/quick_add_screen.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/auth/presentation/pages/auth_screen.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/categories/presentation/pages/categories_screen.dart';
import 'package:cash_compass/features/goals/presentation/pages/goals_screen.dart';
import 'package:cash_compass/features/home/presentation/pages/home_screen.dart';
import 'package:cash_compass/features/profile/presentation/pages/profile_screen.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_bloc.dart';
import 'package:cash_compass/features/recurring/presentation/pages/recurring_form_screen.dart';
import 'package:cash_compass/features/recurring/presentation/pages/recurring_screen.dart';
import 'package:cash_compass/features/shell/presentation/main_shell.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/statement_import/presentation/pages/statement_import_screen.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction_prefill.dart';
import 'package:cash_compass/features/transactions/presentation/pages/transaction_form_screen.dart';
import 'package:cash_compass/features/transactions/presentation/pages/transactions_screen.dart';
import 'package:cash_compass/injection_container.dart';
import 'package:cash_compass/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Builds the router of the app.
///
/// The router watches [authBloc]: when the user logs in or out, it checks
/// [authRedirect] again and moves to the right screen. This replaces the
/// old `_AuthGate` widget.
GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: BlocRefreshListenable(authBloc.stream),
    redirect: (context, state) =>
        authRedirect(authBloc.state.status, state.matchedLocation),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const AuthScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(
          navigationShell: navigationShell,
          location: state.uri.path,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'accounts',
                    builder: (context, state) => const AccountsScreen(),
                  ),
                  _transactionRoute(),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => const TransactionsScreen(),
                routes: [
                  _transactionRoute(),
                  GoRoute(path: 'import', builder: _statementImport),
                  GoRoute(path: 'quick-add', builder: _quickAdd),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.analytics,
                builder: (context, state) => BlocProvider(
                  create: (_) => sl<MonthAdviceBloc>(),
                  child: const AnalyticsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.categories,
                builder: (context, state) => const CategoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'recurring',
                    builder: (context, state) => const RecurringScreen(),
                    routes: [GoRoute(path: ':id', builder: _recurringForm)],
                  ),
                  GoRoute(
                    path: 'goals',
                    builder: (context, state) => const GoalsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

GoRoute _transactionRoute() =>
    GoRoute(path: 'transaction/:id', builder: _transactionForm);

Widget _transactionForm(BuildContext context, GoRouterState state) {
  final id = int.tryParse(state.pathParameters['id']!);
  final transaction = id == null
      ? null
      : context
            .read<TransactionsBloc>()
            .state
            .transactions
            .where((t) => t.id == id)
            .firstOrNull;
  if (id != null && transaction == null) {
    return const _NotFoundScreen('This transaction was not found');
  }
  final accounts = context.read<AccountsBloc>().state.accounts;
  if (accounts.isEmpty) {
    return const _NotFoundScreen('Add an account first');
  }
  return TransactionFormScreen(
    accounts: accounts,
    categories: context.read<CategoriesBloc>().state.categories,
    transaction: transaction,
    prefill: switch (state.extra) {
      final TransactionPrefill prefill when id == null => prefill,
      _ => null,
    },
  );
}

Widget _quickAdd(BuildContext context, GoRouterState state) => BlocProvider(
  create: (_) => sl<QuickAddBloc>(),
  child: const QuickAddScreen(),
);

Widget _statementImport(BuildContext context, GoRouterState state) {
  final accounts = context.read<AccountsBloc>().state.accounts;
  if (accounts.isEmpty) {
    return const _NotFoundScreen('Add an account first');
  }
  return BlocProvider(
    create: (_) => sl<StatementImportBloc>(),
    child: StatementImportScreen(
      accounts: accounts,
      categories: context.read<CategoriesBloc>().state.categories,
    ),
  );
}

Widget _recurringForm(BuildContext context, GoRouterState state) {
  final id = int.tryParse(state.pathParameters['id']!);
  final payment = id == null
      ? null
      : context
            .read<RecurringBloc>()
            .state
            .payments
            .where((p) => p.id == id)
            .firstOrNull;
  if (id != null && payment == null) {
    return const _NotFoundScreen('This regular payment was not found');
  }
  final accounts = context.read<AccountsBloc>().state.accounts;
  if (accounts.isEmpty) {
    return const _NotFoundScreen('Add an account first');
  }
  return RecurringFormScreen(
    accounts: accounts,
    categories: context.read<CategoriesBloc>().state.categories,
    payment: payment,
  );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text(message)),
    );
  }
}

class BlocRefreshListenable extends ChangeNotifier {
  BlocRefreshListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
