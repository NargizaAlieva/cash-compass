import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:equatable/equatable.dart';

enum TransactionsStatus { initial, loading, success, failure }

class TransactionsState extends Equatable {
  const TransactionsState({
    this.status = TransactionsStatus.initial,
    this.transactions = const [],
    this.kindFilter,
    this.changeCount = 0,
    this.errorMessage,
    this.isOffline = false,
  });

  final TransactionsStatus status;

  final List<Transaction> transactions;

  final TransactionKind? kindFilter;

  final int changeCount;

  final String? errorMessage;

  final bool isOffline;

  int get pendingCount => transactions.where((t) => t.isPending).length;

  int get failedCount =>
      transactions.where((t) => t.syncError != null).length;

  List<Transaction> get visibleTransactions => kindFilter == null
      ? transactions
      : transactions.where((t) => t.kind == kindFilter).toList();

  TransactionsState copyWith({
    TransactionsStatus? status,
    List<Transaction>? transactions,
    TransactionKind? Function()? kindFilter,
    int? changeCount,
    String? errorMessage,
    bool? isOffline,
  }) {
    return TransactionsState(
      status: status ?? this.status,
      transactions: transactions ?? this.transactions,
      kindFilter: kindFilter != null ? kindFilter() : this.kindFilter,
      changeCount: changeCount ?? this.changeCount,
      errorMessage: errorMessage,
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props =>
      [
    status,
    transactions,
    kindFilter,
    changeCount,
    errorMessage,
    isOffline,
  ];
}