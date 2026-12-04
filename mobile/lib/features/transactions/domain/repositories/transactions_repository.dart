import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:fpdart/fpdart.dart';

abstract class TransactionsRepository {
  Future<Either<Failure, List<Transaction>>> getTransactions({int limit = 200});

  Future<Either<Failure, Unit>> addTransaction(TransactionDraft draft);

  Future<Either<Failure, Unit>> updateTransaction(
    int id,
    TransactionDraft draft,
  );

  Future<Either<Failure, Unit>> deleteTransaction(int id);
}
