import 'package:cash_compass/features/budgets/domain/entities/budget.dart';

class BudgetsOverviewModel {
  const BudgetsOverviewModel(this.json);

  factory BudgetsOverviewModel.fromJson(Map<String, dynamic> json) =>
      BudgetsOverviewModel(json);

  final Map<String, dynamic> json;

  BudgetsOverview toEntity() => BudgetsOverview(
    month: json['month'] as String,
    items: (json['items'] as List<dynamic>)
        .map((item) => _status(item as Map<String, dynamic>))
        .toList(),
    totalLimit: (json['total_limit'] as num).toDouble(),
    totalSpent: (json['total_spent'] as num).toDouble(),
  );

  static BudgetStatus _status(Map<String, dynamic> json) => BudgetStatus(
    categoryId: json['category_id'] as int,
    limitAmount: (json['limit_amount'] as num).toDouble(),
    spent: (json['spent'] as num).toDouble(),
    remaining: (json['remaining'] as num).toDouble(),
    percent: (json['percent'] as num).toDouble(),
    level: BudgetLevel.values.byName(json['level'] as String),
  );
}
