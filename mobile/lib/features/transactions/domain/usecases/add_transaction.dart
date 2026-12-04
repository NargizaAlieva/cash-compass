import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:cash_compass/features/transactions/domain/usecases/transaction_rules.dart';
import 'package:fpdart/fpdart.dart';

class AddTransaction extends UseCase<Unit, TransactionDraft> {
  const AddTransaction(this._repository);

  final TransactionsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(TransactionDraft draft) async {
    switch (checkTransaction(draft)) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final checked):
        return _repository.addTransaction(checked);
    }
  }
}
