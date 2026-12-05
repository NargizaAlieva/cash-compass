import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:intl/intl.dart';

final _dateFormat = DateFormat('yyyy-MM-dd');

class TransactionModel {
  const TransactionModel(this.json);

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(json);

  final Map<String, dynamic> json;

  Transaction toEntity() => Transaction(
    id: json['id'] as int,
    kind: TransactionKind.values.byName(json['kind'] as String),
    amount: (json['amount'] as num).toDouble(),
    accountId: json['account_id'] as int,
    toAccountId: json['to_account_id'] as int?,
    categoryId: json['category_id'] as int?,
    date: DateTime.parse(json['date'] as String),
    note: json['note'] as String,
    isImpulsive: json['is_impulsive'] as bool,
    recurringPaymentId: json['recurring_payment_id'] as int?,
  );
}

class TransactionDraftModel {
  const TransactionDraftModel(this.draft);

  factory TransactionDraftModel.fromJson(Map<String, dynamic> json) =>
      TransactionDraftModel(
        TransactionDraft(
          kind: TransactionKind.values.byName(json['kind'] as String),
          amount: (json['amount'] as num).toDouble(),
          accountId: json['account_id'] as int,
          toAccountId: json['to_account_id'] as int?,
          categoryId: json['category_id'] as int?,
          date: DateTime.parse(json['date'] as String),
          note: json['note'] as String,
          isImpulsive: json['is_impulsive'] as bool,
        ),
      );

  final TransactionDraft draft;

  Map<String, dynamic> toJson() => {
    'kind': draft.kind.name,
    'amount': draft.amount,
    'account_id': draft.accountId,
    'to_account_id': draft.toAccountId,
    'category_id': draft.categoryId,
    'date': _dateFormat.format(draft.date),
    'note': draft.note,
    'is_impulsive': draft.isImpulsive,
  };
}

class PendingTransactionModel {
  const PendingTransactionModel({
    required this.localId,
    required this.draft,
    this.error,
  });

  factory PendingTransactionModel.fromJson(Map<String, dynamic> json) =>
      PendingTransactionModel(
        localId: json['local_id'] as int,
        draft: TransactionDraftModel.fromJson(
          json['draft'] as Map<String, dynamic>,
        ),
        error: json['error'] as String?,
      );

  final int localId;
  final TransactionDraftModel draft;

  final String? error;

  PendingTransactionModel withError(String? error) =>
      PendingTransactionModel(localId: localId, draft: draft, error: error);

  Map<String, dynamic> toJson() => {
    'local_id': localId,
    'draft': draft.toJson(),
    'error': error,
  };

  Transaction toEntity() {
    final d = draft.draft;
    return Transaction(
      id: localId,
      kind: d.kind,
      amount: d.amount,
      accountId: d.accountId,
      toAccountId: d.toAccountId,
      categoryId: d.categoryId,
      date: d.date,
      note: d.note,
      isImpulsive: d.isImpulsive,
      isPending: true,
      syncError: error,
    );
  }
}
