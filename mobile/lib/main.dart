import 'package:cash_compass/app.dart';
import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/core/storage/token_storage.dart';
import 'package:cash_compass/features/accounts/data/accounts_repository.dart';
import 'package:cash_compass/features/auth/data/auth_repository.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_remote_data_source.dart';
import 'package:cash_compass/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:cash_compass/features/goals/data/goals_repository.dart';
import 'package:cash_compass/features/recurring/data/recurring_repository.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_remote_data_source.dart';
import 'package:cash_compass/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:cash_compass/features/budgets/data/budgets_repository.dart';
import 'package:cash_compass/features/analytics/data/analytics_repository.dart';
import 'package:cash_compass/features/stipend/data/stipend_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);

  runApp(
    CashCompassApp(
      authRepository: AuthRepository(apiClient, tokenStorage),
      accountsRepository: AccountsRepository(apiClient),
      categoriesRepository: CategoriesRepositoryImpl(
        CategoriesRemoteDataSourceImpl(apiClient),
      ),
      transactionsRepository: TransactionsRepositoryImpl(
        TransactionsRemoteDataSourceImpl(apiClient),
      ),
      budgetsRepository: BudgetsRepository(apiClient),
      analyticsRepository: AnalyticsRepository(apiClient),
      stipendRepository: StipendRepository(apiClient),
      recurringRepository: RecurringRepository(apiClient),
      goalsRepository: GoalsRepository(apiClient),
    ),
  );
}