import 'package:cash_compass/features/analytics/domain/usecases/get_month_analytics.dart';
import 'package:cash_compass/features/analytics/presentation/bloc/analytics_event.dart';
import 'package:cash_compass/features/analytics/presentation/bloc/analytics_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'analytics_event.dart';
export 'analytics_state.dart';

class AnalyticsBloc extends Bloc<AnalyticsEvent, AnalyticsState> {
  AnalyticsBloc({required this._getMonthAnalytics, DateTime? now})
    : super(AnalyticsState(month: _firstDay(now ?? DateTime.now()))) {
    on<AnalyticsRequested>((event, emit) => _load(emit));
    on<AnalyticsMonthShifted>(_onMonthShifted);
  }

  final GetMonthAnalytics _getMonthAnalytics;

  static DateTime _firstDay(DateTime date) => DateTime(date.year, date.month);

  Future<void> _onMonthShifted(
    AnalyticsMonthShifted event,
    Emitter<AnalyticsState> emit,
  ) async {
    final month = DateTime(state.month.year, state.month.month + event.offset);
    emit(state.copyWith(month: month));
    await _load(emit);
  }

  Future<void> _load(Emitter<AnalyticsState> emit) async {
    emit(state.copyWith(status: AnalyticsStatus.loading));
    final month = state.month;
    final result = await _getMonthAnalytics(month);
    if (state.month != month) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: AnalyticsStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (data) =>
          emit(state.copyWith(status: AnalyticsStatus.success, data: data)),
    );
  }
}
