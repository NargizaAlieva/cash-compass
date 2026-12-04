import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/auth/domain/usecases/login.dart';
import 'package:cash_compass/features/auth/domain/usecases/logout.dart';
import 'package:cash_compass/features/auth/domain/usecases/register.dart';
import 'package:cash_compass/features/auth/domain/usecases/restore_session.dart';
import 'package:cash_compass/features/auth/domain/usecases/update_stipend_settings.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_event.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'auth_event.dart';
export 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._login,
    required this._register,
    required this._restoreSession,
    required this._logout,
    required this._updateStipendSettings,
  }) : super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthStipendSettingsChanged>(_onStipendSettingsChanged);
  }

  final Login _login;
  final Register _register;
  final RestoreSession _restoreSession;
  final Logout _logout;
  final UpdateStipendSettings _updateStipendSettings;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final result = await _restoreSession(const NoParams());
    result.fold(
      (failure) =>
          emit(AuthState.unauthenticated(errorMessage: failure.message)),
      (user) => emit(
        user == null
            ? const AuthState.unauthenticated()
            : AuthState.authenticated(user),
      ),
    );
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.unauthenticated(isSubmitting: true));
    final result = await _login(
      LoginParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) =>
          emit(AuthState.unauthenticated(errorMessage: failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.unauthenticated(isSubmitting: true));
    final result = await _register(
      RegisterParams(
        name: event.name,
        email: event.email,
        password: event.password,
      ),
    );
    result.fold(
      (failure) =>
          emit(AuthState.unauthenticated(errorMessage: failure.message)),
      (user) => emit(AuthState.authenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _logout(const NoParams());
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onStipendSettingsChanged(
    AuthStipendSettingsChanged event,
    Emitter<AuthState> emit,
  ) async {
    final user = state.user;
    if (user == null) {
      return;
    }
    final result = await _updateStipendSettings(
      StipendSettingsParams(
        stipendDay: event.stipendDay,
        stipendAmount: event.stipendAmount,
      ),
    );
    result.fold(
      (failure) =>
          emit(AuthState.authenticated(user, errorMessage: failure.message)),
      (updated) => emit(AuthState.authenticated(updated)),
    );
  }
}
