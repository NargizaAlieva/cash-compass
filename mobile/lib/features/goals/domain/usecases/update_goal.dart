import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:cash_compass/features/goals/domain/usecases/goal_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class UpdateGoalParams extends Equatable {
  const UpdateGoalParams(this.id, this.draft);

  final int id;
  final GoalDraft draft;

  @override
  List<Object?> get props => [id, draft];
}

class UpdateGoal extends UseCase<Unit, UpdateGoalParams> {
  const UpdateGoal(this._repository);

  final GoalsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateGoalParams params) async {
    switch (checkGoal(params.draft)) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final checked):
        return _repository.updateGoal(params.id, checked);
    }
  }
}
