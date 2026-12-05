import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction_prefill.dart';
import 'package:equatable/equatable.dart';

enum AssistantSource { claude, rules }

class TransactionSuggestion extends Equatable {
  const TransactionSuggestion({
    required this.kind,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.note,
    required this.source,
  });

  final TransactionKind kind;
  final double? amount;
  final DateTime date;
  final int? categoryId;
  final String note;
  final AssistantSource source;

  TransactionPrefill toPrefill() => TransactionPrefill(
    kind: kind,
    date: date,
    amount: amount,
    categoryId: categoryId,
    note: note,
  );

  @override
  List<Object?> get props => [kind, amount, date, categoryId, note, source];
}

class MonthAdvice extends Equatable {
  const MonthAdvice({
    required this.month,
    required this.summary,
    required this.tips,
    required this.source,
  });

  final String month;
  final String summary;
  final List<String> tips;
  final AssistantSource source;

  @override
  List<Object?> get props => [month, summary, tips, source];
}

class CategorySuggestions extends Equatable {
  const CategorySuggestions({required this.categoryIds, required this.source});

  final List<int?> categoryIds;
  final AssistantSource source;

  @override
  List<Object?> get props => [categoryIds, source];
}
