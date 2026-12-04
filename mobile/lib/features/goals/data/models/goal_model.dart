import 'package:cash_compass/features/goals/domain/entities/goal.dart';

class GoalsOverviewModel {
  const GoalsOverviewModel(this.json);

  factory GoalsOverviewModel.fromJson(Map<String, dynamic> json) =>
      GoalsOverviewModel(json);

  final Map<String, dynamic> json;

  GoalsOverview toEntity() => GoalsOverview(
    monthlySaving: (json['monthly_saving'] as num).toDouble(),
    goals: (json['goals'] as List<dynamic>)
        .map((item) => goalFromJson(item as Map<String, dynamic>))
        .toList(),
  );
}

Goal goalFromJson(Map<String, dynamic> json) {
  final forecast = json['forecast_date'] as String?;
  return Goal(
    id: json['id'] as int,
    name: json['name'] as String,
    targetAmount: (json['target_amount'] as num).toDouble(),
    savedAmount: (json['saved_amount'] as num).toDouble(),
    percent: (json['percent'] as num).toDouble(),
    achieved: json['achieved'] as bool,
    monthsLeft: json['months_left'] as int?,
    forecastDate: forecast == null ? null : DateTime.parse(forecast),
  );
}

Map<String, dynamic> goalDraftToJson(GoalDraft draft) => {
  'name': draft.name,
  'target_amount': draft.targetAmount,
  'saved_amount': draft.savedAmount,
};
