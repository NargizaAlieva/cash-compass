import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/core/storage/local_store.dart';
import 'package:cash_compass/core/storage/token_storage.dart';
import 'package:cash_compass/features/accounts/data/datasources/accounts_local_data_source.dart';
import 'package:cash_compass/features/accounts/data/datasources/accounts_remote_data_source.dart';
import 'package:cash_compass/features/accounts/data/repositories/accounts_repository_impl.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:cash_compass/features/accounts/domain/usecases/add_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/delete_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/get_accounts.dart';
import 'package:cash_compass/features/accounts/domain/usecases/update_account.dart';
import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/analytics/data/datasources/analytics_remote_data_source.dart';
import 'package:cash_compass/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:cash_compass/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:cash_compass/features/analytics/domain/usecases/get_month_analytics.dart';
import 'package:cash_compass/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:cash_compass/features/assistant/data/datasources/assistant_remote_data_source.dart';
import 'package:cash_compass/features/assistant/data/repositories/assistant_repository_impl.dart';
import 'package:cash_compass/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:cash_compass/features/assistant/domain/usecases/get_month_advice.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_categories.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_transaction.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cash_compass/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:cash_compass/features/auth/domain/usecases/login.dart';
import 'package:cash_compass/features/auth/domain/usecases/logout.dart';
import 'package:cash_compass/features/auth/domain/usecases/register.dart';
import 'package:cash_compass/features/auth/domain/usecases/restore_session.dart';
import 'package:cash_compass/features/auth/domain/usecases/update_stipend_settings.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/budgets/data/datasources/budgets_remote_data_source.dart';
import 'package:cash_compass/features/budgets/data/repositories/budgets_repository_impl.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:cash_compass/features/budgets/domain/usecases/get_budgets.dart';
import 'package:cash_compass/features/budgets/domain/usecases/remove_budget_limit.dart';
import 'package:cash_compass/features/budgets/domain/usecases/set_budget_limit.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_local_data_source.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_remote_data_source.dart';
import 'package:cash_compass/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:cash_compass/features/categories/domain/usecases/add_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/get_categories.dart';
import 'package:cash_compass/features/categories/domain/usecases/update_category.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:cash_compass/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:cash_compass/features/goals/domain/usecases/add_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/delete_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/get_goals.dart';
import 'package:cash_compass/features/goals/domain/usecases/update_goal.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:cash_compass/features/recurring/data/datasources/recurring_remote_data_source.dart';
import 'package:cash_compass/features/recurring/data/repositories/recurring_repository_impl.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:cash_compass/features/recurring/domain/usecases/add_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/delete_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/get_recurring_payments.dart';
import 'package:cash_compass/features/recurring/domain/usecases/toggle_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/update_recurring_payment.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_bloc.dart';
import 'package:cash_compass/features/stipend/data/datasources/stipend_remote_data_source.dart';
import 'package:cash_compass/features/stipend/data/repositories/stipend_repository_impl.dart';
import 'package:cash_compass/features/stipend/domain/repositories/stipend_repository.dart';
import 'package:cash_compass/features/stipend/domain/usecases/get_stipend_allowance.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_bloc.dart';
import 'package:cash_compass/features/statement_import/data/datasources/statement_import_remote_data_source.dart';
import 'package:cash_compass/features/statement_import/data/repositories/statement_import_repository_impl.dart';
import 'package:cash_compass/features/statement_import/domain/repositories/statement_import_repository.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_local_data_source.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_remote_data_source.dart';
import 'package:cash_compass/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:cash_compass/features/transactions/domain/usecases/add_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/get_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/sync_pending_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/update_transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

void initDependencies() {
  _core();
  _auth();
  _accounts();
  _categories();
  _transactions();
  _assistant();
  _statementImport();
  _budgets();
  _analytics();
  _stipend();
  _recurring();
  _goals();
}

void _core() {
  sl
    ..registerLazySingleton(TokenStorage.new)
    ..registerLazySingleton<LocalStore>(SharedPrefsLocalStore.new)
    ..registerLazySingleton(() => ApiClient(sl()));
}

void _auth() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl(), sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), local: sl()),
    )
    ..registerLazySingleton(() => Login(sl()))
    ..registerLazySingleton(() => Register(sl()))
    ..registerLazySingleton(() => RestoreSession(sl()))
    ..registerLazySingleton(() => Logout(sl()))
    ..registerLazySingleton(() => UpdateStipendSettings(sl()))
    ..registerFactory(
      () => AuthBloc(
        login: sl(),
        register: sl(),
        restoreSession: sl(),
        logout: sl(),
        updateStipendSettings: sl(),
      ),
    );
}

void _accounts() {
  sl
    ..registerLazySingleton<AccountsRemoteDataSource>(
      () => AccountsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AccountsLocalDataSource>(
      () => AccountsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AccountsRepository>(
      () => AccountsRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetAccounts(sl()))
    ..registerLazySingleton(() => AddAccount(sl()))
    ..registerLazySingleton(() => UpdateAccount(sl()))
    ..registerLazySingleton(() => DeleteAccount(sl()))
    ..registerFactory(
      () => AccountsBloc(
        getAccounts: sl(),
        addAccount: sl(),
        updateAccount: sl(),
        deleteAccount: sl(),
      ),
    );
}

void _categories() {
  sl
    ..registerLazySingleton<CategoriesRemoteDataSource>(
      () => CategoriesRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<CategoriesLocalDataSource>(
      () => CategoriesLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<CategoriesRepository>(
      () => CategoriesRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetCategories(sl()))
    ..registerLazySingleton(() => AddCategory(sl()))
    ..registerLazySingleton(() => UpdateCategory(sl()))
    ..registerLazySingleton(() => DeleteCategory(sl()))
    ..registerFactory(
      () => CategoriesBloc(
        getCategories: sl(),
        addCategory: sl(),
        updateCategory: sl(),
        deleteCategory: sl(),
      ),
    );
}

void _transactions() {
  sl
    ..registerLazySingleton<TransactionsRemoteDataSource>(
      () => TransactionsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<TransactionsLocalDataSource>(
      () => TransactionsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<TransactionsRepository>(
      () => TransactionsRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton(() => GetTransactions(sl()))
    ..registerLazySingleton(() => SyncPendingTransactions(sl()))
    ..registerLazySingleton(() => AddTransaction(sl()))
    ..registerLazySingleton(() => UpdateTransaction(sl()))
    ..registerLazySingleton(() => DeleteTransaction(sl()))
    ..registerFactory(
      () => TransactionsBloc(
        getTransactions: sl(),
        addTransaction: sl(),
        updateTransaction: sl(),
        deleteTransaction: sl(),
        syncPending: sl(),
      ),
    );
}

void _assistant() {
  sl
    ..registerLazySingleton<AssistantRemoteDataSource>(
      () => AssistantRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AssistantRepository>(
      () => AssistantRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => SuggestTransaction(sl()))
    ..registerLazySingleton(() => GetMonthAdvice(sl()))
    ..registerLazySingleton(() => SuggestCategories(sl()))
    ..registerFactory(() => QuickAddBloc(suggestTransaction: sl()))
    ..registerFactory(() => MonthAdviceBloc(getMonthAdvice: sl()));
}

void _statementImport() {
  sl
    ..registerLazySingleton<StatementImportRemoteDataSource>(
      () => StatementImportRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<StatementImportRepository>(
      () => StatementImportRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => PreviewStatement(sl()))
    ..registerLazySingleton(() => ConfirmImport(sl()))
    ..registerFactory(
      () => StatementImportBloc(
        previewStatement: sl(),
        confirmImport: sl(),
        suggestCategories: sl(),
      ),
    );
}

void _budgets() {
  sl
    ..registerLazySingleton<BudgetsRemoteDataSource>(
      () => BudgetsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<BudgetsRepository>(
      () => BudgetsRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetBudgets(sl()))
    ..registerLazySingleton(() => SetBudgetLimit(sl()))
    ..registerLazySingleton(() => RemoveBudgetLimit(sl()))
    ..registerFactory(
      () => BudgetsBloc(
        getBudgets: sl(),
        setBudgetLimit: sl(),
        removeBudgetLimit: sl(),
      ),
    );
}

void _analytics() {
  sl
    ..registerLazySingleton<AnalyticsRemoteDataSource>(
      () => AnalyticsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AnalyticsRepository>(
      () => AnalyticsRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetMonthAnalytics(sl()))
    ..registerFactory(() => AnalyticsBloc(getMonthAnalytics: sl()));
}

void _stipend() {
  sl
    ..registerLazySingleton<StipendRemoteDataSource>(
      () => StipendRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<StipendRepository>(
      () => StipendRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetStipendAllowance(sl()))
    ..registerFactory(() => StipendBloc(getAllowance: sl()));
}

void _recurring() {
  sl
    ..registerLazySingleton<RecurringRemoteDataSource>(
      () => RecurringRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<RecurringRepository>(
      () => RecurringRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetRecurringPayments(sl()))
    ..registerLazySingleton(() => AddRecurringPayment(sl()))
    ..registerLazySingleton(() => UpdateRecurringPayment(sl()))
    ..registerLazySingleton(() => ToggleRecurringPayment(sl()))
    ..registerLazySingleton(() => DeleteRecurringPayment(sl()))
    ..registerFactory(
      () => RecurringBloc(
        getPayments: sl(),
        addPayment: sl(),
        updatePayment: sl(),
        togglePayment: sl(),
        deletePayment: sl(),
      ),
    );
}

void _goals() {
  sl
    ..registerLazySingleton<GoalsRemoteDataSource>(
      () => GoalsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<GoalsRepository>(() => GoalsRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetGoals(sl()))
    ..registerLazySingleton(() => AddGoal(sl()))
    ..registerLazySingleton(() => UpdateGoal(sl()))
    ..registerLazySingleton(() => DeleteGoal(sl()))
    ..registerFactory(
      () => GoalsBloc(
        getGoals: sl(),
        addGoal: sl(),
        updateGoal: sl(),
        deleteGoal: sl(),
      ),
    );
}
