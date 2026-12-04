import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/goals/data/datasources/goals_remote_data_source.dart';
import 'package:cash_compass/features/goals/data/models/goal_model.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:fpdart/fpdart.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  const GoalsRepositoryImpl(this._remote);

  final GoalsRemoteDataSource _remote;

  @override
  Future<Either<Failure, GoalsOverview>> getGoals() =>
      guardApiCall(() async => (await _remote.getGoals()).toEntity());

  @override
  Future<Either<Failure, Unit>> addGoal(GoalDraft draft) =>
      guardApiCall(() async {
        await _remote.addGoal(goalDraftToJson(draft));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> updateGoal(int id, GoalDraft draft) =>
      guardApiCall(() async {
        await _remote.updateGoal(id, goalDraftToJson(draft));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deleteGoal(int id) => guardApiCall(() async {
    await _remote.deleteGoal(id);
    return unit;
  });
}
