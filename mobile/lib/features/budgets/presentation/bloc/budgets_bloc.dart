import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/budgets/domain/usecases/get_budgets.dart';
import 'package:cash_compass/features/budgets/domain/usecases/remove_budget_limit.dart';
import 'package:cash_compass/features/budgets/domain/usecases/set_budget_limit.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_event.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'budgets_event.dart';
export 'budgets_state.dart';

class BudgetsBloc extends Bloc<BudgetsEvent, BudgetsState> {
  BudgetsBloc({
    required this._getBudgets,
    required this._setBudgetLimit,
    required this._removeBudgetLimit,
  }) : super(const BudgetsState()) {
    on<BudgetsRequested>(_onRequested);
    on<BudgetLimitSet>(
      (event, emit) => _changeAndReload(
        emit,
        _setBudgetLimit(
          SetBudgetLimitParams(
            categoryId: event.categoryId,
            amount: event.amount,
          ),
        ),
      ),
    );
    on<BudgetLimitRemoved>(
      (event, emit) =>
          _changeAndReload(emit, _removeBudgetLimit(event.categoryId)),
    );
  }

  final GetBudgets _getBudgets;
  final SetBudgetLimit _setBudgetLimit;
  final RemoveBudgetLimit _removeBudgetLimit;

  Future<void> _onRequested(
    BudgetsRequested event,
    Emitter<BudgetsState> emit,
  ) async {
    emit(state.copyWith(status: BudgetsStatus.loading));
    await _load(emit);
  }

  Future<void> _changeAndReload(
    Emitter<BudgetsState> emit,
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

  Future<void> _load(Emitter<BudgetsState> emit) async {
    final result = await _getBudgets(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: BudgetsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (overview) => emit(
        state.copyWith(status: BudgetsStatus.success, items: overview.items),
      ),
    );
  }
}
