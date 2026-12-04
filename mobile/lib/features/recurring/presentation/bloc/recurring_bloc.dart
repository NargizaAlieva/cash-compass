import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/usecases/add_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/delete_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/get_recurring_payments.dart';
import 'package:cash_compass/features/recurring/domain/usecases/toggle_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/update_recurring_payment.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_event.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'recurring_event.dart';
export 'recurring_state.dart';

class RecurringBloc extends Bloc<RecurringEvent, RecurringState> {
  RecurringBloc({
    required this._getPayments,
    required this._addPayment,
    required this._updatePayment,
    required this._togglePayment,
    required this._deletePayment,
  }) : super(const RecurringState()) {
    on<RecurringRequested>((event, emit) async {
      emit(state.copyWith(status: RecurringStatus.loading));
      await _load(emit);
    });
    on<RecurringAdded>(
      (event, emit) => _changeAndReload(emit, _addPayment(event.draft)),
    );
    on<RecurringUpdated>(
      (event, emit) => _changeAndReload(
        emit,
        _updatePayment(UpdateRecurringParams(event.id, event.draft)),
      ),
    );
    on<RecurringToggled>(
      (event, emit) => _changeAndReload(
        emit,
        _togglePayment(
          ToggleRecurringParams(id: event.id, isActive: event.isActive),
        ),
      ),
    );
    on<RecurringDeleted>(
      (event, emit) => _changeAndReload(emit, _deletePayment(event.id)),
    );
  }

  final GetRecurringPayments _getPayments;
  final AddRecurringPayment _addPayment;
  final UpdateRecurringPayment _updatePayment;
  final ToggleRecurringPayment _togglePayment;
  final DeleteRecurringPayment _deletePayment;

  Future<void> _changeAndReload(
    Emitter<RecurringState> emit,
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

  Future<void> _load(Emitter<RecurringState> emit, {int? changeCount}) async {
    final result = await _getPayments(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RecurringStatus.failure,
          changeCount: changeCount,
          errorMessage: failure.message,
        ),
      ),
      (summary) => emit(
        state.copyWith(
          status: RecurringStatus.success,
          payments: summary.items,
          monthlyTotal: summary.monthlyTotal,
          yearlyTotal: summary.yearlyTotal,
          changeCount: changeCount,
        ),
      ),
    );
  }
}
