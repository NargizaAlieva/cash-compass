import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cash_compass/features/auth/data/models/user_model.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({required this._remote, required this._local});

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
  }) => guardApiCall(() async {
    final token = await _remote.login(email: email, password: password);
    await _local.saveToken(token);
    return userFromJson(await _remote.getMe());
  });

  @override
  Future<Either<Failure, User>> register({
    required String name,
    required String email,
    required String password,
  }) => guardApiCall(() async {
    final token = await _remote.register(
      name: name,
      email: email,
      password: password,
    );
    await _local.saveToken(token);
    return userFromJson(await _remote.getMe());
  });

  @override
  Future<Either<Failure, User?>> restoreSession() =>
      guardApiCall<User?>(() async {
        if (await _local.readToken() == null) {
          return null;
        }
        try {
          return userFromJson(await _remote.getMe());
        } on UnauthorizedException {
          await _local.deleteToken();
          return null;
        }
      });

  @override
  Future<Either<Failure, Unit>> logout() async {
    await _local.deleteToken();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, User>> updateStipendSettings({
    required int stipendDay,
    double? stipendAmount,
  }) => guardApiCall(() async {
    final data = await _remote.updateMe({
      'stipend_day': stipendDay,
      'stipend_amount': stipendAmount,
    });
    return userFromJson(data);
  });
}
