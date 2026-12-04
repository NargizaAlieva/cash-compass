import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetGoals extends UseCase<GoalsOverview, NoParams> {
  const GetGoals(this._repository);

  final GoalsRepository _repository;

  @override
  Future<Either<Failure, GoalsOverview>> call(NoParams params) =>
      _repository.getGoals();
}
