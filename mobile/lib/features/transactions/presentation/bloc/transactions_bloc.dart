import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/usecases/add_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/get_transactions.dart';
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
  }) : super(const TransactionsState()) {
    on<TransactionsRequested>(_onRequested);
    on<TransactionsImported>(
      (event, emit) => _load(emit, changeCount: state.changeCount + 1),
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
        await _load(emit, changeCount: state.changeCount + 1);
    }
  }

  Future<void> _load(
    Emitter<TransactionsState> emit, {
    int? changeCount,
  }) async {
    final result = await _getTransactions(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: TransactionsStatus.failure,
          changeCount: changeCount,
          errorMessage: failure.message,
        ),
      ),
      (transactions) => emit(
        state.copyWith(
          status: TransactionsStatus.success,
          transactions: transactions,
          changeCount: changeCount,
        ),
      ),
    );
  }
}
