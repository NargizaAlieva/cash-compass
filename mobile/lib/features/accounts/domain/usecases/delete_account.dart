import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteAccount extends UseCase<Unit, int> {
  const DeleteAccount(this._repository);

  final AccountsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int id) => _repository.deleteAccount(id);
}
