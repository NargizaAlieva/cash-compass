import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteTransaction extends UseCase<Unit, int> {
  const DeleteTransaction(this._repository);

  final TransactionsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int id) =>
      _repository.deleteTransaction(id);
}
