import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:fpdart/fpdart.dart';

const maxTransactionAmount = 1000000000;
const maxNoteLength = 200;

/// The rules of a transaction, checked before anything is sent:
/// - the amount is above 0;
/// - a transfer goes to another account and has no category;
/// - income and expenses have a category and no second account;
/// - only an expense can be impulsive.
///
/// Returns the cleaned draft (trimmed note, fields that do not belong to
/// the kind removed) or the first broken rule.
Either<ValidationFailure, TransactionDraft> checkTransaction(
  TransactionDraft draft,
) {
  if (draft.amount <= 0) {
    return const Left(ValidationFailure('Enter an amount greater than 0'));
  }
  if (draft.amount > maxTransactionAmount) {
    return const Left(ValidationFailure('The amount is too large'));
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
