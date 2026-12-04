import 'package:cash_compass/features/accounts/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/accounts/data/accounts_repository.dart';
import 'package:cash_compass/features/analytics/bloc/analytics_bloc.dart';
import 'package:cash_compass/features/analytics/data/analytics_repository.dart';
import 'package:cash_compass/features/auth/bloc/auth_bloc.dart';
import 'package:cash_compass/features/budgets/bloc/budgets_bloc.dart';
import 'package:cash_compass/features/budgets/data/budgets_repository.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:cash_compass/features/categories/domain/usecases/add_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/get_categories.dart';
import 'package:cash_compass/features/categories/domain/usecases/update_category.dart';
import 'package:cash_compass/features/goals/bloc/goals_bloc.dart';
import 'package:cash_compass/features/goals/data/goals_repository.dart';
import 'package:cash_compass/features/recurring/bloc/recurring_bloc.dart';
import 'package:cash_compass/features/recurring/data/recurring_repository.dart';
import 'package:cash_compass/features/stipend/bloc/stipend_bloc.dart';
import 'package:cash_compass/features/stipend/data/stipend_repository.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:cash_compass/features/transactions/domain/usecases/add_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/get_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/update_transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Main part of the app after login: bottom navigation with 5 tabs.
///
/// GoRouter builds it around the current tab ([navigationShell]); every tab
/// keeps its own back stack. The Blocs are created here, so after logout
/// they are closed and the next user starts with empty data.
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
          create: (context) =>
              AccountsBloc(context.read<AccountsRepository>())
                ..add(const AccountsRequested()),
        ),
        BlocProvider(
          create: (context) {
            final repository = context.read<CategoriesRepository>();
            return CategoriesBloc(
              getCategories: GetCategories(repository),
              addCategory: AddCategory(repository),
              updateCategory: UpdateCategory(repository),
              deleteCategory: DeleteCategory(repository),
            )..add(const CategoriesRequested());
          },
        ),
        BlocProvider(
          create: (context) {
            final repository = context.read<TransactionsRepository>();
            return TransactionsBloc(
              getTransactions: GetTransactions(repository),
              addTransaction: AddTransaction(repository),
              updateTransaction: UpdateTransaction(repository),
              deleteTransaction: DeleteTransaction(repository),
            )..add(const TransactionsRequested());
          },
        ),
        BlocProvider(
          create: (context) =>
              BudgetsBloc(context.read<BudgetsRepository>())
                ..add(const BudgetsRequested()),
        ),
        BlocProvider(
          create: (context) =>
              AnalyticsBloc(context.read<AnalyticsRepository>())
                ..add(const AnalyticsRequested()),
        ),
        BlocProvider(
          create: (context) =>
              StipendBloc(context.read<StipendRepository>())
                ..add(const StipendRequested()),
        ),
        BlocProvider(
          create: (context) =>
              RecurringBloc(context.read<RecurringRepository>())
                ..add(const RecurringRequested()),
        ),
        BlocProvider(
          create: (context) =>
              GoalsBloc(context.read<GoalsRepository>())
                ..add(const GoalsRequested()),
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
