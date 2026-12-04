import 'package:cash_compass/features/analytics/domain/entities/month_analytics.dart';

double _toDouble(Object? value) => (value as num).toDouble();

class MonthAnalyticsModel {
  const MonthAnalyticsModel(this.json);

  factory MonthAnalyticsModel.fromJson(Map<String, dynamic> json) =>
      MonthAnalyticsModel(json);

  final Map<String, dynamic> json;

  MonthAnalytics toEntity() {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) parse) =>
        (json[key] as List<dynamic>)
            .map((item) => parse(item as Map<String, dynamic>))
            .toList();

    return MonthAnalytics(
      month: json['month'] as String,
      income: _toDouble(json['income']),
      expense: _toDouble(json['expense']),
      net: _toDouble(json['net']),
      avgDailyExpense: _toDouble(json['avg_daily_expense']),
      forecastExpense: (json['forecast_expense'] as num?)?.toDouble(),
      previousExpense: _toDouble(json['previous_expense']),
      expenseChangePercent: (json['expense_change_percent'] as num?)
          ?.toDouble(),
      byCategory: list('by_category', categoryAmountFromJson),
      daily: list('daily', dayAmountFromJson),
      categoryChanges: list('category_changes', categoryChangeFromJson),
      impulse: impulseFromJson(json['impulse'] as Map<String, dynamic>),
      anomalies: json['anomalies'] == null
          ? const []
          : list('anomalies', anomalyFromJson),
    );
  }
}

CategoryAmount categoryAmountFromJson(Map<String, dynamic> json) =>
    CategoryAmount(
      categoryId: json['category_id'] as int?,
      amount: _toDouble(json['amount']),
      percent: _toDouble(json['percent']),
    );

DayAmount dayAmountFromJson(Map<String, dynamic> json) => DayAmount(
  date: DateTime.parse(json['date'] as String),
  expense: _toDouble(json['expense']),
);

CategoryChange categoryChangeFromJson(Map<String, dynamic> json) =>
    CategoryChange(
      categoryId: json['category_id'] as int?,
      current: _toDouble(json['current']),
      previous: _toDouble(json['previous']),
      change: _toDouble(json['change']),
    );

ImpulseStats impulseFromJson(Map<String, dynamic> json) => ImpulseStats(
  amount: _toDouble(json['amount']),
  count: json['count'] as int,
  percent: _toDouble(json['percent']),
);

Anomaly anomalyFromJson(Map<String, dynamic> json) {
  final date = json['date'] as String?;
  return Anomaly(
    isPurchase: json['kind'] == 'purchase',
    categoryId: json['category_id'] as int?,
    amount: _toDouble(json['amount']),
    usual: _toDouble(json['usual']),
    times: _toDouble(json['times']),
    date: date == null ? null : DateTime.parse(date),
  );
}
