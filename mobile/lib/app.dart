import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:cash_compass/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:cash_compass/features/auth/domain/usecases/login.dart';
import 'package:cash_compass/features/auth/domain/usecases/logout.dart';
import 'package:cash_compass/features/auth/domain/usecases/register.dart';
import 'package:cash_compass/features/auth/domain/usecases/restore_session.dart';
import 'package:cash_compass/features/auth/domain/usecases/update_stipend_settings.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:cash_compass/features/stipend/domain/repositories/stipend_repository.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:cash_compass/router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

const _seedColor = Color(0xFF0F766E);

class CashCompassApp extends StatefulWidget {
  const CashCompassApp({
    super.key,
    required this.authRepository,
    required this.accountsRepository,
    required this.categoriesRepository,
    required this.transactionsRepository,
    required this.budgetsRepository,
    required this.analyticsRepository,
    required this.stipendRepository,
    required this.recurringRepository,
    required this.goalsRepository,
  });

  final AuthRepository authRepository;
  final AccountsRepository accountsRepository;
  final CategoriesRepository categoriesRepository;
  final TransactionsRepository transactionsRepository;
  final BudgetsRepository budgetsRepository;
  final AnalyticsRepository analyticsRepository;
  final StipendRepository stipendRepository;
  final RecurringRepository recurringRepository;
  final GoalsRepository goalsRepository;

  @override
  State<CashCompassApp> createState() => _CashCompassAppState();
}

class _CashCompassAppState extends State<CashCompassApp> {
  late final AuthBloc _authBloc = AuthBloc(
    login: Login(widget.authRepository),
    register: Register(widget.authRepository),
    restoreSession: RestoreSession(widget.authRepository),
    logout: Logout(widget.authRepository),
    updateStipendSettings: UpdateStipendSettings(widget.authRepository),
  )..add(const AuthStarted());
  late final GoRouter _router = createRouter(_authBloc);

  @override
  void dispose() {
    _router.dispose();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.accountsRepository),
        RepositoryProvider.value(value: widget.categoriesRepository),
        RepositoryProvider.value(value: widget.transactionsRepository),
        RepositoryProvider.value(value: widget.budgetsRepository),
        RepositoryProvider.value(value: widget.analyticsRepository),
        RepositoryProvider.value(value: widget.stipendRepository),
        RepositoryProvider.value(value: widget.recurringRepository),
        RepositoryProvider.value(value: widget.goalsRepository),
      ],
      child: BlocProvider.value(
        value: _authBloc,
        child: MaterialApp.router(
          title: 'CashCompass',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: _seedColor),
          darkTheme: ThemeData(
            colorSchemeSeed: _seedColor,
            brightness: Brightness.dark,
          ),
          routerConfig: _router,
        ),
      ),
    );
  }
}
