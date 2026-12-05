import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:fpdart/fpdart.dart';

/// Works offline too: without internet [getTransactions] returns the
/// history kept from the last time, and [addTransaction] keeps the new one
/// on the device until [syncPending] sends it. A pending transaction
/// (negative id) can be changed and deleted offline as well.
abstract class TransactionsRepository {
  Future<Either<Failure, TransactionsSnapshot>> getTransactions({
    int limit = 200,
  });

  Future<Either<Failure, Unit>> addTransaction(TransactionDraft draft);

  Future<Either<Failure, Unit>> updateTransaction(
    int id,
    TransactionDraft draft,
  );

  Future<Either<Failure, Unit>> deleteTransaction(int id);

  Future<Either<Failure, int>> syncPending();
}
