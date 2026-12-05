import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';

AssistantSource _source(Map<String, dynamic> json) =>
    AssistantSource.values.byName(json['source'] as String);

class TransactionSuggestionModel {
  const TransactionSuggestionModel(this.json);

  final Map<String, dynamic> json;

  TransactionSuggestion toEntity() => TransactionSuggestion(
    kind: TransactionKind.values.byName(json['kind'] as String),
    amount: (json['amount'] as num?)?.toDouble(),
    date: DateTime.parse(json['date'] as String),
    categoryId: json['category_id'] as int?,
    note: json['note'] as String,
    source: _source(json),
  );
}

class MonthAdviceModel {
  const MonthAdviceModel(this.json);

  final Map<String, dynamic> json;

  MonthAdvice toEntity() => MonthAdvice(
    month: json['month'] as String,
    summary: json['summary'] as String,
    tips: [for (final tip in json['tips'] as List<dynamic>) tip as String],
    source: _source(json),
  );
}

class CategorySuggestionsModel {
  const CategorySuggestionsModel(this.json);

  final Map<String, dynamic> json;

  CategorySuggestions toEntity() => CategorySuggestions(
    categoryIds: [
      for (final id in json['category_ids'] as List<dynamic>) id as int?,
    ],
    source: _source(json),
  );
}
