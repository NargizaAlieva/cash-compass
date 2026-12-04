import 'package:equatable/equatable.dart';

class CategoryAmount extends Equatable {
  const CategoryAmount({
    required this.categoryId,
    required this.amount,
    required this.percent,
  });

  final int? categoryId;
  final double amount;
  final double percent;

  @override
  List<Object?> get props => [categoryId, amount, percent];
}

class DayAmount extends Equatable {
  const DayAmount({required this.date, required this.expense});

  final DateTime date;
  final double expense;

  @override
  List<Object?> get props => [date, expense];
}

class CategoryChange extends Equatable {
  const CategoryChange({
    required this.categoryId,
    required this.current,
    required this.previous,
    required this.change,
  });

  final int? categoryId;
  final double current;
  final double previous;

  final double change;

  @override
  List<Object?> get props => [categoryId, current, previous, change];
}

class ImpulseStats extends Equatable {
  const ImpulseStats({
    required this.amount,
    required this.count,
    required this.percent,
  });

  final double amount;
  final int count;
  final double percent;

  @override
  List<Object?> get props => [amount, count, percent];
}

class Anomaly extends Equatable {
  const Anomaly({
    required this.isPurchase,
    required this.categoryId,
    required this.amount,
    required this.usual,
    required this.times,
    this.date,
  });

  final bool isPurchase;
  final int? categoryId;
  final double amount;

  final double usual;
  final double times;
  final DateTime? date;

  @override
  List<Object?> get props => [
    isPurchase,
    categoryId,
    amount,
    usual,
    times,
    date,
  ];
}

class MonthAnalytics extends Equatable {
  const MonthAnalytics({
    required this.month,
    required this.income,
    required this.expense,
    required this.net,
    required this.avgDailyExpense,
    required this.forecastExpense,
    required this.previousExpense,
    required this.expenseChangePercent,
    required this.byCategory,
    required this.daily,
    required this.categoryChanges,
    required this.impulse,
    this.anomalies = const [],
  });

  final String month;
  final double income;
  final double expense;
  final double net;
  final double avgDailyExpense;

  final double? forecastExpense;
  final double previousExpense;

  final double? expenseChangePercent;

  final List<CategoryAmount> byCategory;

  final List<DayAmount> daily;

  final List<CategoryChange> categoryChanges;
  final ImpulseStats impulse;

  final List<Anomaly> anomalies;

  @override
  List<Object?> get props => [
    month,
    income,
    expense,
    net,
    avgDailyExpense,
    forecastExpense,
    previousExpense,
    expenseChangePercent,
    byCategory,
    daily,
    categoryChanges,
    impulse,
    anomalies,
  ];
}
