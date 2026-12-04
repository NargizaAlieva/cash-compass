import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class SetBudgetLimitParams extends Equatable {
  const SetBudgetLimitParams({required this.categoryId, required this.amount});

  final int categoryId;
  final double amount;

  @override
  List<Object?> get props => [categoryId, amount];
}

class SetBudgetLimit extends UseCase<Unit, SetBudgetLimitParams> {
  const SetBudgetLimit(this._repository);

  final BudgetsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(SetBudgetLimitParams params) async {
    final invalid = checkPositiveAmount(
      params.amount,
      message: 'Enter a limit greater than 0',
    );
    if (invalid != null) {
      return Left(invalid);
    }
    return _repository.setLimit(params.categoryId, params.amount);
  }
}
