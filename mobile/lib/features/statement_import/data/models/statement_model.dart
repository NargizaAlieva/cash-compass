import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:intl/intl.dart';

final _dateFormat = DateFormat('yyyy-MM-dd');

class StatementPreviewModel {
  const StatementPreviewModel(this.json);

  factory StatementPreviewModel.fromJson(Map<String, dynamic> json) =>
      StatementPreviewModel(json);

  final Map<String, dynamic> json;

  StatementPreview toEntity() => StatementPreview(
    accountId: json['account_id'] as int,
    skipped: json['skipped'] as int,
    rows: [
      for (final row in json['rows'] as List<dynamic>)
        _row(row as Map<String, dynamic>),
    ],
  );

  static StatementRow _row(Map<String, dynamic> json) => StatementRow(
    date: DateTime.parse(json['date'] as String),
    amount: (json['amount'] as num).toDouble(),
    kind: TransactionKind.values.byName(json['kind'] as String),
    note: json['note'] as String,
    categoryId: json['category_id'] as int?,
    duplicate: json['duplicate'] as bool,
  );
}

class ImportRequestModel {
  const ImportRequestModel(this.accountId, this.rows);

  final int accountId;
  final List<StatementRow> rows;

  Map<String, dynamic> toJson() => {
    'account_id': accountId,
    'rows': [
      for (final row in rows)
        {
          'date': _dateFormat.format(row.date),
          'amount': row.amount,
          'kind': row.kind.name,
          'note': row.note,
          'category_id': row.categoryId,
        },
    ],
  };
}
