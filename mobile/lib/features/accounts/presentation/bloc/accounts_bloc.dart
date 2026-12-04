import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/accounts/domain/usecases/add_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/delete_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/get_accounts.dart';
import 'package:cash_compass/features/accounts/domain/usecases/update_account.dart';
import 'package:cash_compass/features/accounts/presentation/bloc/accounts_event.dart';
import 'package:cash_compass/features/accounts/presentation/bloc/accounts_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'accounts_event.dart';
export 'accounts_state.dart';

class AccountsBloc extends Bloc<AccountsEvent, AccountsState> {
  AccountsBloc({
    required this._getAccounts,
    required this._addAccount,
    required this._updateAccount,
    required this._deleteAccount,
  }) : super(const AccountsState()) {
    on<AccountsRequested>(_onRequested);
    on<AccountAdded>(
      (event, emit) => _changeAndReload(
        emit,
        _addAccount(
          AddAccountParams(
            name: event.name,
            type: event.type,
            balance: event.balance,
          ),
        ),
      ),
    );
    on<AccountUpdated>(
      (event, emit) => _changeAndReload(
        emit,
        _updateAccount(
          UpdateAccountParams(id: event.id, name: event.name, type: event.type),
        ),
      ),
    );
    on<AccountDeleted>(
      (event, emit) => _changeAndReload(emit, _deleteAccount(event.id)),
    );
  }

  final GetAccounts _getAccounts;
  final AddAccount _addAccount;
  final UpdateAccount _updateAccount;
  final DeleteAccount _deleteAccount;

  Future<void> _onRequested(
    AccountsRequested event,
    Emitter<AccountsState> emit,
  ) async {
    emit(state.copyWith(status: AccountsStatus.loading));
    await _load(emit);
  }

  Future<void> _changeAndReload(
    Emitter<AccountsState> emit,
    Future<Either<Failure, Unit>> change,
  ) async {
    emit(state.copyWith());
    switch (await change) {
      case Left(value: final failure):
        emit(state.copyWith(errorMessage: failure.message));
      case Right():
        await _load(emit);
    }
  }

  Future<void> _load(Emitter<AccountsState> emit) async {
    final result = await _getAccounts(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AccountsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          status: AccountsStatus.success,
          accounts: summary.accounts,
          totalBalance: summary.totalBalance,
        ),
      ),
    );
  }
}
