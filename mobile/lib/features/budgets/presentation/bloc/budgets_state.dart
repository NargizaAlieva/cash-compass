import 'package:cash_compass/features/budgets/domain/entities/budget.dart';
import 'package:equatable/equatable.dart';

enum BudgetsStatus { initial, loading, success, failure }

class BudgetsState extends Equatable {
  const BudgetsState({
    this.status = BudgetsStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final BudgetsStatus status;

  final List<BudgetStatus> items;

  final String? errorMessage;

  BudgetStatus? forCategory(int categoryId) =>
      items.where((item) => item.categoryId == categoryId).firstOrNull;

  List<BudgetStatus> get alerts =>
      items.where((item) => item.level != BudgetLevel.ok).toList();

  BudgetsState copyWith({
    BudgetsStatus? status,
    List<BudgetStatus>? items,
    String? errorMessage,
  }) {
    return BudgetsState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, errorMessage];
}