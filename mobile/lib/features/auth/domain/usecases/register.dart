import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:cash_compass/features/auth/domain/usecases/auth_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class RegisterParams extends Equatable {
  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;

  @override
  List<Object?> get props => [name, email, password];
}

class Register extends UseCase<User, RegisterParams> {
  const Register(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(RegisterParams params) async {
    final invalid =
        checkUserName(params.name) ??
        checkEmail(params.email) ??
        checkNewPassword(params.password);
    if (invalid != null) {
      return Left(invalid);
    }
    return _repository.register(
      name: params.name.trim(),
      email: params.email.trim(),
      password: params.password,
    );
  }
}
