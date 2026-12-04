import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_remote_data_source.dart';
import 'package:cash_compass/features/transactions/data/models/transaction_model.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:fpdart/fpdart.dart';

class TransactionsRepositoryImpl implements TransactionsRepository {
  const TransactionsRepositoryImpl(this._remote);

  final TransactionsRemoteDataSource _remote;

  @override
  Future<Either<Failure, List<Transaction>>> getTransactions({
    int limit = 200,
  }) => guardApiCall(() async {
    final models = await _remote.getTransactions(limit: limit);
    return models.map((model) => model.toEntity()).toList();
  });

  @override
  Future<Either<Failure, Unit>> addTransaction(TransactionDraft draft) =>
      guardApiCall(() async {
        await _remote.addTransaction(TransactionDraftModel(draft));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> updateTransaction(
    int id,
    TransactionDraft draft,
  ) => guardApiCall(() async {
    await _remote.updateTransaction(id, TransactionDraftModel(draft));
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> deleteTransaction(int id) =>
      guardApiCall(() async {
        await _remote.deleteTransaction(id);
        return unit;
      });
}
