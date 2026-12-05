import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class AddAccountParams extends Equatable {
  const AddAccountParams({
    required this.name,
    required this.type,
    required this.balance,
  });

  final String name;
  final AccountType type;

  final double balance;

  @override
  List<Object?> get props => [name, type, balance];
}

class AddAccount extends UseCase<Unit, AddAccountParams> {
  const AddAccount(this._repository);

  final AccountsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddAccountParams params) async {
    final invalid = checkName(params.name);
    if (invalid != null) {
      return Left(invalid);
    }
    if (params.balance.abs() > maxAmount) {
      return const Left(ValidationFailure('The amount is too large'));
    }
    final notCents = checkCents(params.balance);
    if (notCents != null) {
      return Left(notCents);
    }
    return _repository.addAccount(
      name: params.name.trim(),
      type: params.type,
      balance: params.balance,
    );
  }
}
