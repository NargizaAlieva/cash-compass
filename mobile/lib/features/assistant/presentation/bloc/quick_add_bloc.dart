import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_transaction.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

sealed class QuickAddEvent extends Equatable {
  const QuickAddEvent();

  @override
  List<Object?> get props => [];
}

final class QuickAddSubmitted extends QuickAddEvent {
  const QuickAddSubmitted(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

enum QuickAddStatus { writing, thinking, ready }

class QuickAddState extends Equatable {
  const QuickAddState({
    this.status = QuickAddStatus.writing,
    this.suggestion,
    this.errorMessage,
  });

  final QuickAddStatus status;
  final TransactionSuggestion? suggestion;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, suggestion, errorMessage];
}

class QuickAddBloc extends Bloc<QuickAddEvent, QuickAddState> {
  QuickAddBloc({required this._suggestTransaction})
    : super(const QuickAddState()) {
    on<QuickAddSubmitted>(_onSubmitted);
  }

  final SuggestTransaction _suggestTransaction;

  Future<void> _onSubmitted(
    QuickAddSubmitted event,
    Emitter<QuickAddState> emit,
  ) async {
    emit(const QuickAddState(status: QuickAddStatus.thinking));
    final result = await _suggestTransaction(event.text);
    switch (result) {
      case Left(value: final failure):
        emit(QuickAddState(errorMessage: failure.message));
      case Right(value: final suggestion):
        emit(
          QuickAddState(status: QuickAddStatus.ready, suggestion: suggestion),
        );
    }
  }
}
