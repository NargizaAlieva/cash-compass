import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_bloc.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_bloc.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(initDependencies);
  tearDownAll(sl.reset);

  test('every Bloc can be built from the container', () {
    final blocs = [
      sl<AuthBloc>(),
      sl<AccountsBloc>(),
      sl<CategoriesBloc>(),
      sl<TransactionsBloc>(),
      sl<BudgetsBloc>(),
      sl<AnalyticsBloc>(),
      sl<StipendBloc>(),
      sl<RecurringBloc>(),
      sl<GoalsBloc>(),
      sl<StatementImportBloc>(),
      sl<QuickAddBloc>(),
      sl<MonthAdviceBloc>(),
    ];
    expect(blocs, hasLength(12));
    for (final bloc in blocs) {
      bloc.close();
    }
  });

  test('Blocs are new every time, repositories are shared', () {
    expect(identical(sl<GoalsBloc>(), sl<GoalsBloc>()), isFalse);
    expect(identical(sl<AuthRepository>(), sl<AuthRepository>()), isTrue);
  });
}
