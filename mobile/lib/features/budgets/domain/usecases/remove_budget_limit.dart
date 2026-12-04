import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:fpdart/fpdart.dart';

class RemoveBudgetLimit extends UseCase<Unit, int> {
  const RemoveBudgetLimit(this._repository);

  final BudgetsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int categoryId) =>
      _repository.removeLimit(categoryId);
}
