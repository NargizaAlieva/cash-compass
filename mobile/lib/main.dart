import 'package:cash_compass/app.dart';
import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/core/storage/token_storage.dart';
import 'package:cash_compass/features/accounts/data/datasources/accounts_remote_data_source.dart';
import 'package:cash_compass/features/accounts/data/repositories/accounts_repository_impl.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cash_compass/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_remote_data_source.dart';
import 'package:cash_compass/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:cash_compass/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:cash_compass/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:cash_compass/features/recurring/data/datasources/recurring_remote_data_source.dart';
import 'package:cash_compass/features/recurring/data/repositories/recurring_repository_impl.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_remote_data_source.dart';
import 'package:cash_compass/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:cash_compass/features/budgets/data/datasources/budgets_remote_data_source.dart';
import 'package:cash_compass/features/budgets/data/repositories/budgets_repository_impl.dart';
import 'package:cash_compass/features/analytics/data/datasources/analytics_remote_data_source.dart';
import 'package:cash_compass/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:cash_compass/features/stipend/data/datasources/stipend_remote_data_source.dart';
import 'package:cash_compass/features/stipend/data/repositories/stipend_repository_impl.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);

  runApp(
    CashCompassApp(
      authRepository: AuthRepositoryImpl(
        remote: AuthRemoteDataSourceImpl(apiClient),
        local: AuthLocalDataSourceImpl(tokenStorage),
      ),
      accountsRepository: AccountsRepositoryImpl(
        AccountsRemoteDataSourceImpl(apiClient),
      ),
      categoriesRepository: CategoriesRepositoryImpl(
        CategoriesRemoteDataSourceImpl(apiClient),
      ),
      transactionsRepository: TransactionsRepositoryImpl(
        TransactionsRemoteDataSourceImpl(apiClient),
      ),
      budgetsRepository: BudgetsRepositoryImpl(
        BudgetsRemoteDataSourceImpl(apiClient),
      ),
      analyticsRepository: AnalyticsRepositoryImpl(
        AnalyticsRemoteDataSourceImpl(apiClient),
      ),
      stipendRepository: StipendRepositoryImpl(
        StipendRemoteDataSourceImpl(apiClient),
      ),
      recurringRepository: RecurringRepositoryImpl(
        RecurringRemoteDataSourceImpl(apiClient),
      ),
      goalsRepository: GoalsRepositoryImpl(
        GoalsRemoteDataSourceImpl(apiClient),
      ),
    ),
  );
}