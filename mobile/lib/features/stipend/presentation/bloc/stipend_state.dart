import 'package:cash_compass/features/stipend/domain/entities/stipend_allowance.dart';
import 'package:equatable/equatable.dart';

enum StipendStatus { initial, loading, success, failure }

class StipendState extends Equatable {
  const StipendState({
    this.status = StipendStatus.initial,
    this.allowance,
    this.errorMessage,
  });

  final StipendStatus status;

  final StipendAllowance? allowance;
  final String? errorMessage;

  StipendState copyWith({
    StipendStatus? status,
    StipendAllowance? allowance,
    String? errorMessage,
  }) {
    return StipendState(
      status: status ?? this.status,
      allowance: allowance ?? this.allowance,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, allowance, errorMessage];
}