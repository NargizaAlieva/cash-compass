import 'package:cash_compass/features/accounts/domain/entities/account.dart';

class AccountsSummaryModel {
  const AccountsSummaryModel(this.json);

  factory AccountsSummaryModel.fromJson(Map<String, dynamic> json) =>
      AccountsSummaryModel(json);

  final Map<String, dynamic> json;

  AccountsSummary toEntity() => AccountsSummary(
    accounts: (json['accounts'] as List<dynamic>)
        .map((item) => accountFromJson(item as Map<String, dynamic>))
        .toList(),
    totalBalance: (json['total_balance'] as num).toDouble(),
  );
}

Account accountFromJson(Map<String, dynamic> json) => Account(
  id: json['id'] as int,
  name: json['name'] as String,
  type: AccountType.values.byName(json['type'] as String),
  currency: json['currency'] as String,
  balance: (json['balance'] as num).toDouble(),
);
