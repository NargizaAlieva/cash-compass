import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/usecases/add_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/get_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/sync_pending_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/update_transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_event.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'transactions_event.dart';
export 'transactions_state.dart';

class TransactionsBloc extends Bloc<TransactionsEvent, TransactionsState> {
  TransactionsBloc({
    required this._getTransactions,
    required this._addTransaction,
    required this._updateTransaction,
    required this._deleteTransaction,
    required this._syncPending,
  }) : super(const TransactionsState()) {
    on<TransactionsRequested>(_onRequested);
    on<TransactionsImported>(
      (event, emit) => _load(emit, changed: true),
    );
    on<TransactionsFilterChanged>(
      (event, emit) => emit(state.copyWith(kindFilter: () => event.kind)),
    );
    on<TransactionAdded>(
      (event, emit) => _changeAndReload(emit, _addTransaction(event.draft)),
    );
    on<TransactionUpdated>(
      (event, emit) => _changeAndReload(
        emit,
        _updateTransaction(UpdateTransactionParams(event.id, event.draft)),
      ),
    );
    on<TransactionDeleted>(
      (event, emit) => _changeAndReload(emit, _deleteTransaction(event.id)),
    );
  }

  final GetTransactions _getTransactions;
  final AddTransaction _addTransaction;
  final UpdateTransaction _updateTransaction;
  final DeleteTransaction _deleteTransaction;
  final SyncPendingTransactions _syncPending;

  Future<void> _onRequested(
    TransactionsRequested event,
    Emitter<TransactionsState> emit,
  ) async {
    emit(state.copyWith(status: TransactionsStatus.loading));
    await _load(emit);
  }

  Future<void> _changeAndReload(
    Emitter<TransactionsState> emit,
    Future<Either<Failure, Unit>> change,
  ) async {
    emit(state.copyWith());
    switch (await change) {
      case Left(value: final failure):
        emit(state.copyWith(errorMessage: failure.message));
      case Right():
        await _load(emit, changed: true);
    }
  }

  Future<void> _load(
    Emitter<TransactionsState> emit, {
    bool changed = false,
  }) async {
    final sent = (await _syncPending(const NoParams())).getOrElse((_) => 0);
    final result = await _getTransactions(const NoParams());
    switch (result) {
      case Left(value: final failure):
        emit(
          state.copyWith(
            status: TransactionsStatus.failure,
            changeCount: changed || sent > 0 ? state.changeCount + 1 : null,
            errorMessage: failure.message,
          ),
        );
      case Right(value: final snapshot):
        final serverChanged = sent > 0 || (changed && !snapshot.isOffline);
        emit(
          state.copyWith(
            status: TransactionsStatus.success,
            transactions: snapshot.transactions,
            isOffline: snapshot.isOffline,
            changeCount: serverChanged ? state.changeCount + 1 : null,
          ),
        );
    }
  }
}
