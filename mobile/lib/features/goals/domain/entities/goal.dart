import 'package:equatable/equatable.dart';

class Goal extends Equatable {
  const Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.percent,
    required this.achieved,
    this.monthsLeft,
    this.forecastDate,
  });

  final int id;
  final String name;
  final double targetAmount;
  final double savedAmount;
  final double percent;
  final bool achieved;

  final int? monthsLeft;
  final DateTime? forecastDate;

  double get remaining =>
      (targetAmount - savedAmount).clamp(0, double.infinity).toDouble();

  @override
  List<Object?> get props => [
    id,
    name,
    targetAmount,
    savedAmount,
    percent,
    achieved,
    monthsLeft,
    forecastDate,
  ];
}

class GoalsOverview extends Equatable {
  const GoalsOverview({required this.monthlySaving, required this.goals});

  final double monthlySaving;
  final List<Goal> goals;

  @override
  List<Object?> get props => [monthlySaving, goals];
}

class GoalDraft extends Equatable {
  const GoalDraft({
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
  });

  final String name;
  final double targetAmount;
  final double savedAmount;

  @override
  List<Object?> get props => [name, targetAmount, savedAmount];
}
