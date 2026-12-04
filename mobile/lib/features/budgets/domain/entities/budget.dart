import 'package:equatable/equatable.dart';

enum BudgetLevel { ok, warning, over }

class BudgetStatus extends Equatable {
  const BudgetStatus({
    required this.categoryId,
    required this.limitAmount,
    required this.spent,
    required this.remaining,
    required this.percent,
    required this.level,
  });

  final int categoryId;
  final double limitAmount;
  final double spent;

  final double remaining;

  final double percent;
  final BudgetLevel level;

  @override
  List<Object?> get props => [
    categoryId,
    limitAmount,
    spent,
    remaining,
    percent,
    level,
  ];
}

class BudgetsOverview extends Equatable {
  const BudgetsOverview({
    required this.month,
    required this.items,
    required this.totalLimit,
    required this.totalSpent,
  });

  final String month;
  final List<BudgetStatus> items;
  final double totalLimit;
  final double totalSpent;

  @override
  List<Object?> get props => [month, items, totalLimit, totalSpent];
}
