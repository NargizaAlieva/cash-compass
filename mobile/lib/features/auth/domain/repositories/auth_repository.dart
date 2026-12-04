import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:fpdart/fpdart.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, User?>> restoreSession();

  Future<Either<Failure, Unit>> logout();

  Future<Either<Failure, User>> updateStipendSettings({
    required int stipendDay,
    double? stipendAmount,
  });
}
