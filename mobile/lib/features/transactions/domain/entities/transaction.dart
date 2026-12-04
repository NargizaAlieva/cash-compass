import 'package:equatable/equatable.dart';

enum TransactionKind { expense, income, transfer }

class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.kind,
    required this.amount,
    required this.accountId,
    required this.date,
    this.toAccountId,
    this.categoryId,
    this.note = '',
    this.isImpulsive = false,
    this.recurringPaymentId,
  });

  final int id;
  final TransactionKind kind;

  final double amount;
  final int accountId;

  final int? toAccountId;

  final int? categoryId;
  final DateTime date;
  final String note;
  final bool isImpulsive;

  final int? recurringPaymentId;

  @override
  List<Object?> get props => [
    id,
    kind,
    amount,
    accountId,
    toAccountId,
    categoryId,
    date,
    note,
    isImpulsive,
    recurringPaymentId,
  ];
}

class TransactionDraft extends Equatable {
  const TransactionDraft({
    required this.kind,
    required this.amount,
    required this.accountId,
    required this.date,
    this.toAccountId,
    this.categoryId,
    this.note = '',
    this.isImpulsive = false,
  });

  final TransactionKind kind;
  final double amount;
  final int accountId;
  final int? toAccountId;
  final int? categoryId;
  final DateTime date;
  final String note;
  final bool isImpulsive;

  TransactionDraft copyWith({
    int? Function()? toAccountId,
    int? Function()? categoryId,
    String? note,
    bool? isImpulsive,
  }) {
    return TransactionDraft(
      kind: kind,
      amount: amount,
      accountId: accountId,
      date: date,
      toAccountId: toAccountId != null ? toAccountId() : this.toAccountId,
      categoryId: categoryId != null ? categoryId() : this.categoryId,
      note: note ?? this.note,
      isImpulsive: isImpulsive ?? this.isImpulsive,
    );
  }

  @override
  List<Object?> get props => [
    kind,
    amount,
    accountId,
    toAccountId,
    categoryId,
    date,
    note,
    isImpulsive,
  ];
}
