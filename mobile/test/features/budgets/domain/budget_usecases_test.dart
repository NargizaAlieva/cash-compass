import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:cash_compass/features/budgets/domain/usecases/remove_budget_limit.dart';
import 'package:cash_compass/features/budgets/domain/usecases/set_budget_limit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockBudgetsRepository extends Mock implements BudgetsRepository {}

void main() {
  late MockBudgetsRepository repository;

  setUp(() => repository = MockBudgetsRepository());

  test('SetBudgetLimit saves a limit above 0', () async {
    when(() => repository.setLimit(1, 5000))
        .thenAnswer((_) async => const Right(unit));

    final result = await SetBudgetLimit(repository)(
      const SetBudgetLimitParams(categoryId: 1, amount: 5000),
    );

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('a limit of 0 is refused before the request', () async {
    final result = await SetBudgetLimit(repository)(
      const SetBudgetLimitParams(categoryId: 1, amount: 0),
    );

    expect(
      result,
      const Left<Failure, Unit>(
        ValidationFailure('Enter a limit greater than 0'),
      ),
    );
    verifyNever(() => repository.setLimit(any(), any()));
  });

  test('RemoveBudgetLimit removes by category id', () async {
    when(() => repository.removeLimit(3))
        .thenAnswer((_) async => const Right(unit));

    expect(
      await RemoveBudgetLimit(repository)(3),
      const Right<Failure, Unit>(unit),
    );
  });
}
