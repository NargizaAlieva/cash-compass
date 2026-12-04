import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:cash_compass/features/auth/domain/usecases/auth_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class LoginParams extends Equatable {
  const LoginParams({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class Login extends UseCase<User, LoginParams> {
  const Login(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(LoginParams params) async {
    final invalid = checkEmail(params.email);
    if (invalid != null) {
      return Left(invalid);
    }
    if (params.password.isEmpty) {
      return const Left(ValidationFailure('Enter your password'));
    }
    return _repository.login(
      email: params.email.trim(),
      password: params.password,
    );
  }
}
