import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/budgets/domain/entities/budget.dart';
import 'package:fpdart/fpdart.dart';

abstract class BudgetsRepository {
  Future<Either<Failure, BudgetsOverview>> getBudgets();

  Future<Either<Failure, Unit>> setLimit(int categoryId, double amount);

  Future<Either<Failure, Unit>> removeLimit(int categoryId);
}
