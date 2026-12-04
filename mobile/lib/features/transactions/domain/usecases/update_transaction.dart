import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:cash_compass/features/transactions/domain/usecases/transaction_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class UpdateTransactionParams extends Equatable {
  const UpdateTransactionParams(this.id, this.draft);

  final int id;
  final TransactionDraft draft;

  @override
  List<Object?> get props => [id, draft];
}

class UpdateTransaction extends UseCase<Unit, UpdateTransactionParams> {
  const UpdateTransaction(this._repository);

  final TransactionsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateTransactionParams params) async {
    switch (checkTransaction(params.draft)) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final checked):
        return _repository.updateTransaction(params.id, checked);
    }
  }
}
