import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/stipend/domain/usecases/get_stipend_allowance.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_event.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'stipend_event.dart';
export 'stipend_state.dart';

class StipendBloc extends Bloc<StipendEvent, StipendState> {
  StipendBloc({required this._getAllowance}) : super(const StipendState()) {
    on<StipendRequested>(_onRequested);
  }

  final GetStipendAllowance _getAllowance;

  Future<void> _onRequested(
    StipendRequested event,
    Emitter<StipendState> emit,
  ) async {
    emit(state.copyWith(status: StipendStatus.loading));
    final result = await _getAllowance(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StipendStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (allowance) => emit(
        state.copyWith(status: StipendStatus.success, allowance: allowance),
      ),
    );
  }
}
