import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:cash_compass/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:cash_compass/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

class MockLocal extends Mock implements AuthLocalDataSource {}

const meJson = {
  'id': 1,
  'email': 'aizada@example.com',
  'name': 'Aizada',
  'stipend_day': 25,
  'stipend_amount': 1500,
};

void main() {
  late MockRemote remote;
  late MockLocal local;
  late AuthRepositoryImpl repository;

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repository = AuthRepositoryImpl(remote: remote, local: local);
    when(() => local.saveToken(any())).thenAnswer((_) async {});
    when(() => local.deleteToken()).thenAnswer((_) async {});
    when(() => local.saveUser(any())).thenAnswer((_) async {});
    when(() => local.readUser()).thenAnswer((_) async => null);
    when(() => local.clearCache()).thenAnswer((_) async {});
  });

  test('login saves the token, then loads the user', () async {
    when(() => remote.login(email: 'aizada@example.com', password: 'secret1'))
        .thenAnswer((_) async => 'token-123');
    when(() => remote.getMe()).thenAnswer((_) async => meJson);

    final result = await repository.login(
      email: 'aizada@example.com',
      password: 'secret1',
    );

    final user = result.getRight().toNullable()!;
    expect(user.stipendDay, 25);
    expect(user.stipendAmount, 1500.0);
    verifyInOrder([
      () => local.clearCache(),
      () => local.saveToken('token-123'),
      () => remote.getMe(),
      () => local.saveUser(meJson),
    ]);
  });

  test(
    'a wrong password becomes UnauthorizedFailure, nothing is saved',
    () async {
      when(
        () => remote.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const UnauthorizedException('Invalid email or password'));

      final result = await repository.login(email: 'a@b.cd', password: 'wrong');

      expect(
        result,
        const Left<Failure, User>(
          UnauthorizedFailure('Invalid email or password'),
        ),
      );
      verifyNever(() => local.saveToken(any()));
    },
  );

  group('restoreSession', () {
    test('without a saved token there is no user and no request', () async {
      when(() => local.readToken()).thenAnswer((_) async => null);

      final result = await repository.restoreSession();

      expect(result, const Right<Failure, User?>(null));
      verifyNever(() => remote.getMe());
    });

    test('an expired token is forgotten', () async {
      when(() => local.readToken()).thenAnswer((_) async => 'old');
      when(() => remote.getMe()).thenThrow(const UnauthorizedException());

      final result = await repository.restoreSession();

      expect(result, const Right<Failure, User?>(null));
      verify(() => local.deleteToken()).called(1);
    });

    test('no connection keeps the token and returns a failure', () async {
      when(() => local.readToken()).thenAnswer((_) async => 'token');
      when(() => remote.getMe()).thenThrow(const NetworkException());

      final result = await repository.restoreSession();

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
      verifyNever(() => local.deleteToken());
    });
  });

  test('logout deletes the token', () async {
    expect(await repository.logout(), const Right<Failure, Unit>(unit));
    verify(() => local.deleteToken()).called(1);
  });

  group('offline', () {
    test('the app opens with the user from the last time', () async {
      when(() => local.readToken()).thenAnswer((_) async => 'token-123');
      when(() => remote.getMe()).thenThrow(const NetworkException());
      when(() => local.readUser()).thenAnswer((_) async => meJson);

      final result = await repository.restoreSession();

      expect(result.getRight().toNullable()!.name, 'Aizada');
      verifyNever(() => local.deleteToken());
    });

    test('without a saved user it is a NetworkFailure', () async {
      when(() => local.readToken()).thenAnswer((_) async => 'token-123');
      when(() => remote.getMe()).thenThrow(const NetworkException());

      final result = await repository.restoreSession();

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    });

    test('an expired token forgets the saved data too', () async {
      when(() => local.readToken()).thenAnswer((_) async => 'old');
      when(() => remote.getMe()).thenThrow(const UnauthorizedException());

      final result = await repository.restoreSession();

      expect(result, const Right<Failure, User?>(null));
      verify(() => local.clearCache()).called(1);
    });

    test('logout forgets the saved data', () async {
      await repository.logout();

      verify(() => local.deleteToken()).called(1);
      verify(() => local.clearCache()).called(1);
    });
  });
}
