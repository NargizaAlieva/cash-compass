import 'package:equatable/equatable.dart';

class StipendAllowance extends Equatable {
  const StipendAllowance({
    required this.configured,
    this.stipendDay,
    this.nextStipendDate,
    this.daysLeft,
    this.balance,
    this.reservedForPayments,
    this.dailyAllowance,
    this.spentToday,
    this.leftToday,
  });

  final bool configured;
  final int? stipendDay;
  final DateTime? nextStipendDate;

  final int? daysLeft;
  final double? balance;

  final double? reservedForPayments;

  final double? dailyAllowance;
  final double? spentToday;

  final double? leftToday;

  @override
  List<Object?> get props => [
    configured,
    stipendDay,
    nextStipendDate,
    daysLeft,
    balance,
    reservedForPayments,
    dailyAllowance,
    spentToday,
    leftToday,
  ];
}
