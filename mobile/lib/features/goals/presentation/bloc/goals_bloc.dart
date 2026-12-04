import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/goals/domain/usecases/add_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/delete_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/get_goals.dart';
import 'package:cash_compass/features/goals/domain/usecases/update_goal.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_event.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'goals_event.dart';
export 'goals_state.dart';

class GoalsBloc extends Bloc<GoalsEvent, GoalsState> {
  GoalsBloc({
    required this._getGoals,
    required this._addGoal,
    required this._updateGoal,
    required this._deleteGoal,
  }) : super(const GoalsState()) {
    on<GoalsRequested>((event, emit) async {
      emit(state.copyWith(status: GoalsStatus.loading));
      await _load(emit);
    });
    on<GoalAdded>(
      (event, emit) => _changeAndReload(emit, _addGoal(event.draft)),
    );
    on<GoalUpdated>(
      (event, emit) => _changeAndReload(
        emit,
        _updateGoal(UpdateGoalParams(event.id, event.draft)),
      ),
    );
    on<GoalDeleted>(
      (event, emit) => _changeAndReload(emit, _deleteGoal(event.id)),
    );
  }

  final GetGoals _getGoals;
  final AddGoal _addGoal;
  final UpdateGoal _updateGoal;
  final DeleteGoal _deleteGoal;

  Future<void> _changeAndReload(
    Emitter<GoalsState> emit,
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

  Future<void> _load(Emitter<GoalsState> emit) async {
    final result = await _getGoals(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: GoalsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (overview) => emit(
        state.copyWith(
          status: GoalsStatus.success,
          goals: overview.goals,
          monthlySaving: overview.monthlySaving,
        ),
      ),
    );
  }
}
