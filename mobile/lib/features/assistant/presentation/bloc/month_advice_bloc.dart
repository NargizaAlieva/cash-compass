import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/usecases/get_month_advice.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

sealed class MonthAdviceEvent extends Equatable {
  const MonthAdviceEvent();

  @override
  List<Object?> get props => [];
}

final class MonthAdviceRequested extends MonthAdviceEvent {
  const MonthAdviceRequested(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

enum MonthAdviceStatus { idle, loading, ready }

class MonthAdviceState extends Equatable {
  const MonthAdviceState({
    this.status = MonthAdviceStatus.idle,
    this.advice,
    this.errorMessage,
  });

  final MonthAdviceStatus status;
  final MonthAdvice? advice;
  final String? errorMessage;

  MonthAdvice? adviceFor(DateTime month) =>
      advice?.month == monthKey(month) ? advice : null;

  @override
  List<Object?> get props => [status, advice, errorMessage];
}

class MonthAdviceBloc extends Bloc<MonthAdviceEvent, MonthAdviceState> {
  MonthAdviceBloc({required this._getMonthAdvice})
    : super(const MonthAdviceState()) {
    on<MonthAdviceRequested>(_onRequested);
  }

  final GetMonthAdvice _getMonthAdvice;

  Future<void> _onRequested(
    MonthAdviceRequested event,
    Emitter<MonthAdviceState> emit,
  ) async {
    emit(
      MonthAdviceState(status: MonthAdviceStatus.loading, advice: state.advice),
    );
    final result = await _getMonthAdvice(event.month);
    switch (result) {
      case Left(value: final failure):
        emit(
          MonthAdviceState(advice: state.advice, errorMessage: failure.message),
        );
      case Right(value: final advice):
        emit(MonthAdviceState(status: MonthAdviceStatus.ready, advice: advice));
    }
  }
}
