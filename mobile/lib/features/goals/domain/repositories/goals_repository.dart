import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:fpdart/fpdart.dart';

abstract class GoalsRepository {
  Future<Either<Failure, GoalsOverview>> getGoals();

  Future<Either<Failure, Unit>> addGoal(GoalDraft draft);

  Future<Either<Failure, Unit>> updateGoal(int id, GoalDraft draft);

  Future<Either<Failure, Unit>> deleteGoal(int id);
}
