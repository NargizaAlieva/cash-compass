import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:fpdart/fpdart.dart';

abstract class AccountsRepository {
  Future<Either<Failure, AccountsSummary>> getAccounts();

  Future<Either<Failure, Unit>> addAccount({
    required String name,
    required AccountType type,
    required double balance,
  });

  Future<Either<Failure, Unit>> updateAccount({
    required int id,
    required String name,
    required AccountType type,
  });

  Future<Either<Failure, Unit>> deleteAccount(int id);
}
