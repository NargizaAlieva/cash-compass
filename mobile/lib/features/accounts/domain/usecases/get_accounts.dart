import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetAccounts extends UseCase<AccountsSummary, NoParams> {
  const GetAccounts(this._repository);

  final AccountsRepository _repository;

  @override
  Future<Either<Failure, AccountsSummary>> call(NoParams params) =>
      _repository.getAccounts();
}
