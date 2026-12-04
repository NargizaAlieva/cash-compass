import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:equatable/equatable.dart';

enum AccountsStatus { initial, loading, success, failure }

class AccountsState extends Equatable {
  const AccountsState({
    this.status = AccountsStatus.initial,
    this.accounts = const [],
    this.totalBalance = 0,
    this.errorMessage,
  });

  final AccountsStatus status;
  final List<Account> accounts;
  final double totalBalance;

  final String? errorMessage;

  AccountsState copyWith({
    AccountsStatus? status,
    List<Account>? accounts,
    double? totalBalance,
    String? errorMessage,
  }) {
    return AccountsState(
      status: status ?? this.status,
      accounts: accounts ?? this.accounts,
      totalBalance: totalBalance ?? this.totalBalance,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, accounts, totalBalance, errorMessage];
}