import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_bloc.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_bloc.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Main part of the app after login: bottom navigation with 5 tabs.
///
/// GoRouter builds it around the current tab ([navigationShell]); every tab
/// keeps its own back stack. The Blocs come from the container ([sl]) as
/// factories and live as long as the shell, so after logout they are closed
/// and the next user starts with empty data.
class MainShell extends StatelessWidget {
  const MainShell({
    super.key,
    required this.navigationShell,
    required this.location,
  });

  final StatefulNavigationShell navigationShell;

  final String location;

  bool get _onTab => Uri.parse(location).pathSegments.length <= 1;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<AccountsBloc>()..add(const AccountsRequested()),
        ),
        BlocProvider(
          create: (_) => sl<CategoriesBloc>()..add(const CategoriesRequested()),
        ),
        BlocProvider(
          create: (_) =>
              sl<TransactionsBloc>()..add(const TransactionsRequested()),
        ),
        BlocProvider(
          create: (_) => sl<BudgetsBloc>()..add(const BudgetsRequested()),
        ),
        BlocProvider(
          create: (_) => sl<AnalyticsBloc>()..add(const AnalyticsRequested()),
        ),
        BlocProvider(
          create: (_) => sl<StipendBloc>()..add(const StipendRequested()),
        ),
        BlocProvider(
          create: (_) => sl<RecurringBloc>()..add(const RecurringRequested()),
        ),
        BlocProvider(
          create: (_) => sl<GoalsBloc>()..add(const GoalsRequested()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<TransactionsBloc, TransactionsState>(
            listenWhen: (previous, current) =>
                previous.changeCount != current.changeCount,
            listener: (context, state) {
              context.read<AccountsBloc>().add(const AccountsRequested());
              context.read<BudgetsBloc>().add(const BudgetsRequested());
              context.read<AnalyticsBloc>().add(const AnalyticsRequested());
              context.read<StipendBloc>().add(const StipendRequested());
              context.read<GoalsBloc>().add(const GoalsRequested());
            },
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (previous, current) =>
                previous.user?.stipendDay != current.user?.stipendDay,
            listener: (context, state) =>
                context.read<StipendBloc>().add(const StipendRequested()),
          ),
          BlocListener<RecurringBloc, RecurringState>(
            listenWhen: (previous, current) =>
                previous.changeCount != current.changeCount,
            listener: (context, state) {
              context.read<TransactionsBloc>().add(
                const TransactionsRequested(),
              );
              context.read<AccountsBloc>().add(const AccountsRequested());
              context.read<BudgetsBloc>().add(const BudgetsRequested());
              context.read<AnalyticsBloc>().add(const AnalyticsRequested());
              context.read<StipendBloc>().add(const StipendRequested());
            },
          ),
          BlocListener<CategoriesBloc, CategoriesState>(
            listenWhen: (previous, current) =>
                current.categories.length < previous.categories.length,
            listener: (context, state) =>
                context.read<BudgetsBloc>().add(const BudgetsRequested()),
          ),
          BlocListener<BudgetsBloc, BudgetsState>(
            listenWhen: (previous, current) =>
                current.errorMessage != null &&
                previous.errorMessage != current.errorMessage,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            },
          ),
        ],
        child: Scaffold(
          body: navigationShell,
          bottomNavigationBar: !_onTab
              ? null
              : NavigationBar(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: (index) => navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  ),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: 'History',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.pie_chart_outline),
                      selectedIcon: Icon(Icons.pie_chart),
                      label: 'Analytics',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.category_outlined),
                      selectedIcon: Icon(Icons.category),
                      label: 'Categories',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: 'Profile',
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
