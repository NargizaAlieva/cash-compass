import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/accounts/data/datasources/accounts_remote_data_source.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:fpdart/fpdart.dart';

class AccountsRepositoryImpl implements AccountsRepository {
  const AccountsRepositoryImpl(this._remote);

  final AccountsRemoteDataSource _remote;

  @override
  Future<Either<Failure, AccountsSummary>> getAccounts() =>
      guardApiCall(() async => (await _remote.getAccounts()).toEntity());

  @override
  Future<Either<Failure, Unit>> addAccount({
    required String name,
    required AccountType type,
    required double balance,
  }) => guardApiCall(() async {
    await _remote.addAccount({
      'name': name,
      'type': type.name,
      'balance': balance,
    });
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> updateAccount({
    required int id,
    required String name,
    required AccountType type,
  }) => guardApiCall(() async {
    await _remote.updateAccount(id, {'name': name, 'type': type.name});
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> deleteAccount(int id) => guardApiCall(() async {
    await _remote.deleteAccount(id);
    return unit;
  });
}
