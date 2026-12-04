import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/budgets/data/datasources/budgets_remote_data_source.dart';
import 'package:cash_compass/features/budgets/data/models/budget_model.dart';
import 'package:cash_compass/features/budgets/data/repositories/budgets_repository_impl.dart';
import 'package:cash_compass/features/budgets/domain/entities/budget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements BudgetsRemoteDataSource {}

void main() {
  test('the server JSON becomes BudgetsOverview', () {
    final overview = BudgetsOverviewModel.fromJson({
      'month': '2026-12',
      'items': [
        {
          'category_id': 5,
          'limit_amount': 2000,
          'spent': 3500,
          'remaining': -1500,
          'percent': 175.0,
          'level': 'over',
        },
      ],
      'total_limit': 2000,
      'total_spent': 3500,
    }).toEntity();

    final item = overview.items.single;
    expect(item.level, BudgetLevel.over);
    expect(item.remaining, -1500.0);
    expect(overview.month, '2026-12');
  });

  test('no connection becomes NetworkFailure', () async {
    final remote = MockRemote();
    when(() => remote.getBudgets()).thenThrow(const NetworkException());

    final result = await BudgetsRepositoryImpl(remote).getBudgets();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });
}
