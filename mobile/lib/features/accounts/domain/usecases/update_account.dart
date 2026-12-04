import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class UpdateAccountParams extends Equatable {
  const UpdateAccountParams({
    required this.id,
    required this.name,
    required this.type,
  });

  final int id;
  final String name;
  final AccountType type;

  @override
  List<Object?> get props => [id, name, type];
}

class UpdateAccount extends UseCase<Unit, UpdateAccountParams> {
  const UpdateAccount(this._repository);

  final AccountsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateAccountParams params) async {
    final invalid = checkName(params.name);
    if (invalid != null) {
      return Left(invalid);
    }
    return _repository.updateAccount(
      id: params.id,
      name: params.name.trim(),
      type: params.type,
    );
  }
}
