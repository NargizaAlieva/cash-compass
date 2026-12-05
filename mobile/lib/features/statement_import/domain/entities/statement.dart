import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:equatable/equatable.dart';

class StatementFile extends Equatable {
  const StatementFile({required this.name, required this.bytes});

  final String name;
  final List<int> bytes;

  @override
  List<Object?> get props => [name, bytes.length];
}

class StatementRow extends Equatable {
  const StatementRow({
    required this.date,
    required this.amount,
    required this.kind,
    required this.note,
    required this.categoryId,
    required this.duplicate,
  });

  final DateTime date;
  final double amount;
  final TransactionKind kind;
  final String note;
  final int? categoryId;
  final bool duplicate;

  StatementRow withCategory(int categoryId) => StatementRow(
    date: date,
    amount: amount,
    kind: kind,
    note: note,
    categoryId: categoryId,
    duplicate: duplicate,
  );

  @override
  List<Object?> get props => [date, amount, kind, note, categoryId, duplicate];
}

class StatementPreview extends Equatable {
  const StatementPreview({
    required this.accountId,
    required this.rows,
    required this.skipped,
  });

  final int accountId;
  final List<StatementRow> rows;

  final int skipped;

  @override
  List<Object?> get props => [accountId, rows, skipped];
}
