import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:cash_compass/features/goals/domain/usecases/add_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/calculate_what_if.dart';
import 'package:cash_compass/features/goals/domain/usecases/goal_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGoalsRepository extends Mock implements GoalsRepository {}

const laptop = Goal(
  id: 1,
  name: 'Laptop',
  targetAmount: 60000,
  savedAmount: 15000,
  percent: 25,
  achieved: false,
);

void main() {
  test('monthsToCollect is the forecast math', () {
    expect(monthsToCollect(300000, 30000), 10);
    expect(monthsToCollect(300000, 40000), 8);
    expect(monthsToCollect(300000, 0), isNull);
    expect(monthsToCollect(0, 0), 0);
  });

  group('CalculateWhatIf', () {
    test('saving more brings the first open goal sooner', () {
      final result = const CalculateWhatIf()(
        const WhatIfParams(
          monthlySpending: 5000,
          percent: 30,
          goals: [laptop],
          monthlySaving: 4500,
        ),
      );
      expect(result.monthlyCut, 1500);
      expect(result.yearlyCut, 18000);
      expect(result.monthsNow, 10);
      expect(result.monthsAfter, 8);
      expect(result.monthsSooner, 2);
    });

    test('without saving now, the goal is reachable only by spending less', () {
      final result = const CalculateWhatIf()(
        const WhatIfParams(
          monthlySpending: 3000,
          percent: 50,
          goals: [laptop],
          monthlySaving: 0,
        ),
      );
      expect(result.monthsNow, isNull);
      expect(result.monthsAfter, 30);
      expect(result.reachableOnlyThisWay, isTrue);
    });

    test('achieved goals are skipped', () {
      const done = Goal(
        id: 2,
        name: 'Phone',
        targetAmount: 1,
        savedAmount: 1,
        percent: 100,
        achieved: true,
      );
      final result = const CalculateWhatIf()(
        const WhatIfParams(
          monthlySpending: 1000,
          percent: 10,
          goals: [done],
          monthlySaving: 100,
        ),
      );
      expect(result.goal, isNull);
      expect(result.monthlyCut, 100);
    });
  });

  test('AddGoal refuses a target of 0 and trims the name', () async {
    final repository = MockGoalsRepository();
    registerFallbackValue(
      const GoalDraft(name: '', targetAmount: 0, savedAmount: 0),
    );
    when(() => repository.addGoal(any()))
        .thenAnswer((_) async => const Right(unit));

    final bad = await AddGoal(repository)(
      const GoalDraft(name: 'Trip', targetAmount: 0, savedAmount: 0),
    );
    final good = await AddGoal(repository)(
      const GoalDraft(name: ' Trip ', targetAmount: 20000, savedAmount: 6000),
    );

    expect(
      bad,
      const Left<Failure, Unit>(
        ValidationFailure('Enter a target greater than 0'),
      ),
    );
    expect(good, const Right<Failure, Unit>(unit));
    final saved =
        verify(() => repository.addGoal(captureAny())).captured.single
            as GoalDraft;
    expect(saved.name, 'Trip');
  });
}
