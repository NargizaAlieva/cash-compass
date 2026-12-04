import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/budgets/domain/entities/budget.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetBudgets extends UseCase<BudgetsOverview, NoParams> {
  const GetBudgets(this._repository);

  final BudgetsRepository _repository;

  @override
  Future<Either<Failure, BudgetsOverview>> call(NoParams params) =>
      _repository.getBudgets();
}
