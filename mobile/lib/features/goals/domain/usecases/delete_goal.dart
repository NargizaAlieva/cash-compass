import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/goals/domain/repositories/goals_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteGoal extends UseCase<Unit, int> {
  const DeleteGoal(this._repository);

  final GoalsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int id) => _repository.deleteGoal(id);
}
