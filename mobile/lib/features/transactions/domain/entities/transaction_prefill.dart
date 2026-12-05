import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:equatable/equatable.dart';

class TransactionPrefill extends Equatable {
  const TransactionPrefill({
    required this.kind,
    required this.date,
    this.amount,
    this.categoryId,
    this.note = '',
  });

  final TransactionKind kind;
  final DateTime date;
  final double? amount;
  final int? categoryId;
  final String note;

  @override
  List<Object?> get props => [kind, date, amount, categoryId, note];
}
