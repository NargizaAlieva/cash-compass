import 'package:equatable/equatable.dart';

class RecurringPayment extends Equatable {
  const RecurringPayment({
    required this.id,
    required this.name,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    required this.dayOfMonth,
    required this.nextDate,
    required this.isActive,
  });

  final int id;
  final String name;
  final double amount;
  final int accountId;
  final int categoryId;
  final int dayOfMonth;
  final DateTime nextDate;

  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    name,
    amount,
    accountId,
    categoryId,
    dayOfMonth,
    nextDate,
    isActive,
  ];
}

class RecurringDraft extends Equatable {
  const RecurringDraft({
    required this.name,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    required this.dayOfMonth,
  });

  final String name;
  final double amount;
  final int accountId;
  final int categoryId;
  final int dayOfMonth;

  @override
  List<Object?> get props => [name, amount, accountId, categoryId, dayOfMonth];
}

class RecurringSummary extends Equatable {
  const RecurringSummary({
    required this.items,
    required this.monthlyTotal,
    required this.yearlyTotal,
  });

  final List<RecurringPayment> items;
  final double monthlyTotal;
  final double yearlyTotal;

  @override
  List<Object?> get props => [items, monthlyTotal, yearlyTotal];
}
