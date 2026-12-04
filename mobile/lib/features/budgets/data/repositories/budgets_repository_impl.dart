import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/budgets/data/datasources/budgets_remote_data_source.dart';
import 'package:cash_compass/features/budgets/domain/entities/budget.dart';
import 'package:cash_compass/features/budgets/domain/repositories/budgets_repository.dart';
import 'package:fpdart/fpdart.dart';

class BudgetsRepositoryImpl implements BudgetsRepository {
  const BudgetsRepositoryImpl(this._remote);

  final BudgetsRemoteDataSource _remote;

  @override
  Future<Either<Failure, BudgetsOverview>> getBudgets() =>
      guardApiCall(() async => (await _remote.getBudgets()).toEntity());

  @override
  Future<Either<Failure, Unit>> setLimit(int categoryId, double amount) =>
      guardApiCall(() async {
        await _remote.setLimit(categoryId, amount);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> removeLimit(int categoryId) =>
      guardApiCall(() async {
        await _remote.removeLimit(categoryId);
        return unit;
      });
}
