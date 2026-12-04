import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';

class RecurringSummaryModel {
  const RecurringSummaryModel(this.json);

  factory RecurringSummaryModel.fromJson(Map<String, dynamic> json) =>
      RecurringSummaryModel(json);

  final Map<String, dynamic> json;

  RecurringSummary toEntity() => RecurringSummary(
    items: (json['items'] as List<dynamic>)
        .map((item) => recurringPaymentFromJson(item as Map<String, dynamic>))
        .toList(),
    monthlyTotal: (json['monthly_total'] as num).toDouble(),
    yearlyTotal: (json['yearly_total'] as num).toDouble(),
  );
}

RecurringPayment recurringPaymentFromJson(Map<String, dynamic> json) =>
    RecurringPayment(
      id: json['id'] as int,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      accountId: json['account_id'] as int,
      categoryId: json['category_id'] as int,
      dayOfMonth: json['day_of_month'] as int,
      nextDate: DateTime.parse(json['next_date'] as String),
      isActive: json['is_active'] as bool,
    );

Map<String, dynamic> recurringDraftToJson(RecurringDraft draft) => {
  'name': draft.name,
  'amount': draft.amount,
  'account_id': draft.accountId,
  'category_id': draft.categoryId,
  'day_of_month': draft.dayOfMonth,
};
