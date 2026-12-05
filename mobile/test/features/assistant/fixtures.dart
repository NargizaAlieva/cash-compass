import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';

final coffee = TransactionSuggestion(
  kind: TransactionKind.expense,
  amount: 180,
  date: DateTime(2026, 12, 4),
  categoryId: 1,
  note: 'coffee',
  source: AssistantSource.claude,
);

const decemberAdvice = MonthAdvice(
  month: '2026-12',
  summary: 'In 2026-12 you spent 9280 som and got 8000 som.',
  tips: ['Most of the money went to Food: 44% of all spending.'],
  source: AssistantSource.rules,
);
