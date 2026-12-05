import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:fpdart/fpdart.dart';

Either<ValidationFailure, GoalDraft> checkGoal(GoalDraft draft) {
  final invalid =
      checkName(draft.name) ??
      checkPositiveAmount(
        draft.targetAmount,
        message: 'Enter a target greater than 0',
      );
  if (invalid != null) {
    return Left(invalid);
  }
  if (draft.savedAmount < 0 || draft.savedAmount > maxAmount) {
    return const Left(ValidationFailure('Enter a saved amount from 0'));
  }
  final notCents = checkCents(draft.savedAmount);
  if (notCents != null) {
    return Left(notCents);
  }
  return Right(
    GoalDraft(
      name: draft.name.trim(),
      targetAmount: draft.targetAmount,
      savedAmount: draft.savedAmount,
    ),
  );
}

int? monthsToCollect(double remaining, double monthlySaving) {
  if (remaining <= 0) {
    return 0;
  }
  if (monthlySaving <= 0) {
    return null;
  }
  return (remaining / monthlySaving).ceil();
}
