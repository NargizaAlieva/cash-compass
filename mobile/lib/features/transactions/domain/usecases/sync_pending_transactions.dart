import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:fpdart/fpdart.dart';

class SyncPendingTransactions extends UseCase<int, NoParams> {
  const SyncPendingTransactions(this._repository);

  final TransactionsRepository _repository;

  @override
  Future<Either<Failure, int>> call(NoParams params) =>
      _repository.syncPending();
}
