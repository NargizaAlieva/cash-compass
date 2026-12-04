import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:cash_compass/features/auth/domain/usecases/login.dart';
import 'package:cash_compass/features/auth/domain/usecases/register.dart';
import 'package:cash_compass/features/auth/domain/usecases/update_stipend_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const user = User(id: 1, email: 'aizada@example.com', name: 'Aizada');

void main() {
  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  group('Login', () {
    test('trims the email and signs in', () async {
      when(
        () =>
            repository.login(email: 'aizada@example.com', password: 'secret1'),
      ).thenAnswer((_) async => const Right(user));

      final result = await Login(repository)(
        const LoginParams(email: ' aizada@example.com ', password: 'secret1'),
      );

      expect(result, const Right<Failure, User>(user));
    });

    test('a wrong email or an empty password never reach the server', () async {
      expect(
        await Login(repository)(
          const LoginParams(email: 'aizada', password: 'secret1'),
        ),
        const Left<Failure, User>(ValidationFailure('Enter a valid email')),
      );
      expect(
        await Login(repository)(
          const LoginParams(email: 'aizada@example.com', password: ''),
        ),
        const Left<Failure, User>(ValidationFailure('Enter your password')),
      );
      verifyNever(
        () => repository.login(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      );
    });
  });

  group('Register', () {
    test('needs a name and a password of at least 6 characters', () async {
      expect(
        (await Register(repository)(
          const RegisterParams(
            name: ' ',
            email: 'aizada@example.com',
            password: 'secret1',
          ),
        )).getLeft().toNullable(),
        const ValidationFailure('Enter your name'),
      );
      expect(
        (await Register(repository)(
          const RegisterParams(
            name: 'Aizada',
            email: 'aizada@example.com',
            password: '123',
          ),
        )).getLeft().toNullable(),
        isA<ValidationFailure>(),
      );
    });

    test('a valid form creates the account', () async {
      when(
        () => repository.register(
          name: 'Aizada',
          email: 'aizada@example.com',
          password: 'secret1',
        ),
      ).thenAnswer((_) async => const Right(user));

      final result = await Register(repository)(
        const RegisterParams(
          name: ' Aizada ',
          email: 'aizada@example.com',
          password: 'secret1',
        ),
      );

      expect(result, const Right<Failure, User>(user));
    });
  });

  test('UpdateStipendSettings checks the day', () async {
    final result = await UpdateStipendSettings(repository)(
      const StipendSettingsParams(stipendDay: 32),
    );
    expect(
      result,
      const Left<Failure, User>(ValidationFailure('Choose a day from 1 to 31')),
    );
  });
}
