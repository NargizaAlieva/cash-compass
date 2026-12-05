import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetTransactions extends UseCase<TransactionsSnapshot, NoParams> {
  const GetTransactions(this._repository);

  final TransactionsRepository _repository;

  @override
  Future<Either<Failure, TransactionsSnapshot>> call(NoParams params) =>
      _repository.getTransactions();
}
