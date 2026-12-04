import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:fpdart/fpdart.dart';

Either<ValidationFailure, RecurringDraft> checkRecurring(RecurringDraft draft) {
  final invalid = checkName(draft.name) ?? checkPositiveAmount(draft.amount);
  if (invalid != null) {
    return Left(invalid);
  }
  if (draft.dayOfMonth < 1 || draft.dayOfMonth > 31) {
    return const Left(ValidationFailure('Choose a day from 1 to 31'));
  }
  return Right(
    RecurringDraft(
      name: draft.name.trim(),
      amount: draft.amount,
      accountId: draft.accountId,
      categoryId: draft.categoryId,
      dayOfMonth: draft.dayOfMonth,
    ),
  );
}
