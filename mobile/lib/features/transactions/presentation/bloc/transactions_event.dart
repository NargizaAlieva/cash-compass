import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:equatable/equatable.dart';

sealed class TransactionsEvent extends Equatable {
  const TransactionsEvent();

  @override
  List<Object?> get props => [];
}

final class TransactionsRequested extends TransactionsEvent {
  const TransactionsRequested();
}

final class TransactionsImported extends TransactionsEvent {
  const TransactionsImported();
}

final class TransactionsFilterChanged extends TransactionsEvent {
  const TransactionsFilterChanged(this.kind);

  final TransactionKind? kind;

  @override
  List<Object?> get props => [kind];
}

final class TransactionAdded extends TransactionsEvent {
  const TransactionAdded(this.draft);

  final TransactionDraft draft;

  @override
  List<Object?> get props => [draft];
}

final class TransactionUpdated extends TransactionsEvent {
  const TransactionUpdated(this.id, this.draft);

  final int id;
  final TransactionDraft draft;

  @override
  List<Object?> get props => [id, draft];
}

final class TransactionDeleted extends TransactionsEvent {
  const TransactionDeleted(this.id);

  final int id;

  @override
  List<Object?> get props => [id];
}
