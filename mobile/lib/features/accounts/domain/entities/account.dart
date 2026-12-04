import 'package:equatable/equatable.dart';

enum AccountType { cash, card }

class Account extends Equatable {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.balance,
  });

  final int id;
  final String name;
  final AccountType type;
  final String currency;
  final double balance;

  @override
  List<Object?> get props => [id, name, type, currency, balance];
}

class AccountsSummary extends Equatable {
  const AccountsSummary({required this.accounts, required this.totalBalance});

  final List<Account> accounts;
  final double totalBalance;

  @override
  List<Object?> get props => [accounts, totalBalance];
}
