import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/goal_rules.dart';
import 'package:equatable/equatable.dart';

class WhatIfParams extends Equatable {
  const WhatIfParams({
    required this.monthlySpending,
    required this.percent,
    required this.goals,
    required this.monthlySaving,
  });

  final double monthlySpending;

  final double percent;
  final List<Goal> goals;

  final double monthlySaving;

  @override
  List<Object?> get props => [monthlySpending, percent, goals, monthlySaving];
}

class WhatIfResult extends Equatable {
  const WhatIfResult({
    required this.monthlyCut,
    this.goal,
    this.monthsNow,
    this.monthsAfter,
  });

  final double monthlyCut;
  double get yearlyCut => monthlyCut * 12;

  final Goal? goal;

  final int? monthsNow;

  final int? monthsAfter;

  int? get monthsSooner {
    final now = monthsNow;
    final after = monthsAfter;
    return now != null && after != null && after < now ? now - after : null;
  }

  bool get reachableOnlyThisWay => monthsAfter != null && monthsNow == null;

  @override
  List<Object?> get props => [monthlyCut, goal, monthsNow, monthsAfter];
}

class CalculateWhatIf {
  const CalculateWhatIf();

  WhatIfResult call(WhatIfParams params) {
    final cut = params.monthlySpending * params.percent / 100;
    final goal = params.goals.where((g) => !g.achieved).firstOrNull;
    if (goal == null) {
      return WhatIfResult(monthlyCut: cut);
    }
    return WhatIfResult(
      monthlyCut: cut,
      goal: goal,
      monthsNow: monthsToCollect(goal.remaining, params.monthlySaving),
      monthsAfter: monthsToCollect(goal.remaining, params.monthlySaving + cut),
    );
  }
}
