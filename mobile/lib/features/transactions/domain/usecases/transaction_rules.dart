import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:fpdart/fpdart.dart';

const maxNoteLength = 200;

Either<ValidationFailure, TransactionDraft> checkTransaction(
  TransactionDraft draft,
) {
  final invalidAmount = checkPositiveAmount(draft.amount);
  if (invalidAmount != null) {
    return Left(invalidAmount);
  }
  final note = draft.note.trim();
  if (note.length > maxNoteLength) {
    return const Left(
      ValidationFailure('The note can be at most $maxNoteLength characters'),
    );
  }

  if (draft.kind == TransactionKind.transfer) {
    if (draft.toAccountId == null) {
      return const Left(ValidationFailure('Choose an account to transfer to'));
    }
    if (draft.toAccountId == draft.accountId) {
      return const Left(ValidationFailure('Choose a different account'));
    }
    return Right(
      draft.copyWith(categoryId: () => null, note: note, isImpulsive: false),
    );
  }

  if (draft.categoryId == null) {
    return const Left(ValidationFailure('Choose a category'));
  }
  return Right(
    draft.copyWith(
      toAccountId: () => null,
      note: note,
      isImpulsive: draft.kind == TransactionKind.expense && draft.isImpulsive,
    ),
  );
}
