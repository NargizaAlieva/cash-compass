import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:cash_compass/features/goals/data/models/goal_model.dart';
import 'package:cash_compass/features/goals/data/repositories/goals_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements GoalsRemoteDataSource {}

void main() {
  test('the server JSON becomes GoalsOverview', () {
    final overview = GoalsOverviewModel.fromJson({
      'monthly_saving': 30000,
      'goals': [
        {
          'id': 1,
          'name': 'Laptop',
          'target_amount': 400000,
          'saved_amount': 100000,
          'percent': 25.0,
          'achieved': false,
          'months_left': 10,
          'forecast_date': '2027-09-01',
        },
      ],
    }).toEntity();
    final goal = overview.goals.single;
    expect(goal.forecastDate, DateTime(2027, 9));
    expect(goal.remaining, 300000);
    expect(overview.monthlySaving, 30000.0);
  });

  test('a server error becomes ServerFailure', () async {
    final remote = MockRemote();
    when(() => remote.deleteGoal(9))
        .thenThrow(const ServerException('Goal not found', statusCode: 404));

    final result = await GoalsRepositoryImpl(remote).deleteGoal(9);

    expect(
      result.getLeft().toNullable(),
      const ServerFailure('Goal not found'),
    );
  });
}
