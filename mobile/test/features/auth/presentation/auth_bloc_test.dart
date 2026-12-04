import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/domain/usecases/login.dart';
import 'package:cash_compass/features/auth/domain/usecases/logout.dart';
import 'package:cash_compass/features/auth/domain/usecases/register.dart';
import 'package:cash_compass/features/auth/domain/usecases/restore_session.dart';
import 'package:cash_compass/features/auth/domain/usecases/update_stipend_settings.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockLogin extends Mock implements Login {}

class MockRegister extends Mock implements Register {}

class MockRestoreSession extends Mock implements RestoreSession {}

class MockLogout extends Mock implements Logout {}

class MockUpdateStipendSettings extends Mock implements UpdateStipendSettings {}

const user = User(id: 1, email: 'test@example.com', name: 'Test');
const updated = User(
  id: 1,
  email: 'test@example.com',
  name: 'Test',
  stipendDay: 25,
  stipendAmount: 1500,
);

void main() {
  late MockLogin login;
  late MockRegister register;
  late MockRestoreSession restoreSession;
  late MockLogout logout;
  late MockUpdateStipendSettings updateStipend;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const LoginParams(email: '', password: ''));
    registerFallbackValue(
      const RegisterParams(name: '', email: '', password: ''),
    );
    registerFallbackValue(const StipendSettingsParams(stipendDay: 1));
  });

  setUp(() {
    login = MockLogin();
    register = MockRegister();
    restoreSession = MockRestoreSession();
    logout = MockLogout();
    updateStipend = MockUpdateStipendSettings();
  });

  AuthBloc buildBloc() => AuthBloc(
    login: login,
    register: register,
    restoreSession: restoreSession,
    logout: logout,
    updateStipendSettings: updateStipend,
  );

  test('initial state is unknown', () {
    expect(buildBloc().state, const AuthState.unknown());
  });

  group('AuthStarted', () {
    blocTest<AuthBloc, AuthState>(
      'emits authenticated when a session is saved',
      build: () {
        when(() => restoreSession(any()))
            .thenAnswer((_) async => const Right(user));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthStarted()),
      expect: () => [const AuthState.authenticated(user)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits unauthenticated when there is no session',
      build: () {
        when(() => restoreSession(any()))
            .thenAnswer((_) async => const Right(null));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthStarted()),
      expect: () => [const AuthState.unauthenticated()],
    );
  });

  group('AuthLoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits submitting, then authenticated on success',
      build: () {
        when(() => login(any())).thenAnswer((_) async => const Right(user));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: 'test@example.com', password: '123456'),
      ),
      expect: () => [
        const AuthState.unauthenticated(isSubmitting: true),
        const AuthState.authenticated(user),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits submitting, then the error on a wrong password',
      build: () {
        when(() => login(any())).thenAnswer(
          (_) async =>
              const Left(UnauthorizedFailure('Invalid email or password')),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: 'test@example.com', password: 'wrong'),
      ),
      expect: () => [
        const AuthState.unauthenticated(isSubmitting: true),
        const AuthState.unauthenticated(
          errorMessage: 'Invalid email or password',
        ),
      ],
    );
  });

  blocTest<AuthBloc, AuthState>(
    'AuthRegisterRequested shows a taken email',
    build: () {
      when(() => register(any())).thenAnswer(
        (_) async => const Left(ServerFailure('Email is already registered')),
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(
      const AuthRegisterRequested(
        name: 'Test',
        email: 'test@example.com',
        password: '123456',
      ),
    ),
    expect: () => [
      const AuthState.unauthenticated(isSubmitting: true),
      const AuthState.unauthenticated(
        errorMessage: 'Email is already registered',
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'AuthLogoutRequested clears the session',
    build: () {
      when(() => logout(any())).thenAnswer((_) async => const Right(unit));
      return buildBloc();
    },
    seed: () => const AuthState.authenticated(user),
    act: (bloc) => bloc.add(const AuthLogoutRequested()),
    expect: () => [const AuthState.unauthenticated()],
    verify: (_) => verify(() => logout(any())).called(1),
  );

  group('stipend settings', () {
    blocTest<AuthBloc, AuthState>(
      'saves the stipend day and updates the user',
      build: () {
        when(() => updateStipend(any()))
            .thenAnswer((_) async => const Right(updated));
        return buildBloc();
      },
      seed: () => const AuthState.authenticated(user),
      act: (bloc) => bloc.add(
        const AuthStipendSettingsChanged(stipendDay: 25, stipendAmount: 1500),
      ),
      expect: () => [const AuthState.authenticated(updated)],
    );

    blocTest<AuthBloc, AuthState>(
      'stays logged in and shows the error if saving fails',
      build: () {
        when(() => updateStipend(any())).thenAnswer(
          (_) async =>
              const Left(ServerFailure('Please check the entered data')),
        );
        return buildBloc();
      },
      seed: () => const AuthState.authenticated(user),
      act: (bloc) => bloc.add(const AuthStipendSettingsChanged(stipendDay: 25)),
      expect: () => [
        const AuthState.authenticated(
          user,
          errorMessage: 'Please check the entered data',
        ),
      ],
    );
  });
}
