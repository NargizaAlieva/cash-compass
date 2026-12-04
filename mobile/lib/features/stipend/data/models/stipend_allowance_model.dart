import 'package:cash_compass/features/stipend/domain/entities/stipend_allowance.dart';

double? _toDouble(Object? value) => (value as num?)?.toDouble();

class StipendAllowanceModel {
  const StipendAllowanceModel(this.json);

  factory StipendAllowanceModel.fromJson(Map<String, dynamic> json) =>
      StipendAllowanceModel(json);

  final Map<String, dynamic> json;

  StipendAllowance toEntity() {
    final next = json['next_stipend_date'] as String?;
    return StipendAllowance(
      configured: json['configured'] as bool,
      stipendDay: json['stipend_day'] as int?,
      nextStipendDate: next == null ? null : DateTime.parse(next),
      daysLeft: json['days_left'] as int?,
      balance: _toDouble(json['balance']),
      reservedForPayments: _toDouble(json['reserved_for_payments']),
      dailyAllowance: _toDouble(json['daily_allowance']),
      spentToday: _toDouble(json['spent_today']),
      leftToday: _toDouble(json['left_today']),
    );
  }
}
