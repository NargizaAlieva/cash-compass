import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:cash_compass/features/goals/domain/usecases/goal_rules.dart';
import 'package:fpdart/fpdart.dart';

class AddGoal extends UseCase<Unit, GoalDraft> {
  const AddGoal(this._repository);

  final GoalsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(GoalDraft draft) async {
    switch (checkGoal(draft)) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final checked):
        return _repository.addGoal(checked);
    }
  }
}
