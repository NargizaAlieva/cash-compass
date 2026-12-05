import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';

const csvFile = StatementFile(name: 'mbank.CSV', bytes: [68, 97, 116, 101]);

final glovo = StatementRow(
  date: DateTime(2026, 12, 1),
  amount: 450,
  kind: TransactionKind.expense,
  note: 'Glovo order',
  categoryId: 1,
  duplicate: false,
);

final stipendRow = StatementRow(
  date: DateTime(2026, 12, 2),
  amount: 8000,
  kind: TransactionKind.income,
  note: 'Stipend for December',
  categoryId: 11,
  duplicate: true,
);

final unknownShop = StatementRow(
  date: DateTime(2026, 12, 3),
  amount: 99.5,
  kind: TransactionKind.expense,
  note: 'Unknown shop',
  categoryId: null,
  duplicate: false,
);

final preview = StatementPreview(
  accountId: 1,
  rows: [glovo, stipendRow, unknownShop],
  skipped: 1,
);
