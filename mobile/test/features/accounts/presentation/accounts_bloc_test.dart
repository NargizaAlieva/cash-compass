import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/add_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/delete_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/get_accounts.dart';
import 'package:cash_compass/features/accounts/domain/usecases/update_account.dart';
import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetAccounts extends Mock implements GetAccounts {}

class MockAddAccount extends Mock implements AddAccount {}

class MockUpdateAccount extends Mock implements UpdateAccount {}

class MockDeleteAccount extends Mock implements DeleteAccount {}

const cash = Account(
  id: 1,
  name: 'Cash',
  type: AccountType.cash,
  currency: 'KGS',
  balance: 2500,
);
const mbank = Account(
  id: 2,
  name: 'MBank',
  type: AccountType.card,
  currency: 'KGS',
  balance: 29500,
);

void main() {
  late MockGetAccounts getAccounts;
  late MockAddAccount addAccount;
  late MockDeleteAccount deleteAccount;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const AddAccountParams(name: '', type: AccountType.cash, balance: 0),
    );
  });

  setUp(() {
    getAccounts = MockGetAccounts();
    addAccount = MockAddAccount();
    deleteAccount = MockDeleteAccount();
  });

  AccountsBloc buildBloc() => AccountsBloc(
    getAccounts: getAccounts,
    addAccount: addAccount,
    updateAccount: MockUpdateAccount(),
    deleteAccount: deleteAccount,
  );

  blocTest<AccountsBloc, AccountsState>(
    'AccountsRequested loads accounts and the total',
    build: () {
      when(() => getAccounts(any())).thenAnswer(
        (_) async => const Right(
          AccountsSummary(accounts: [cash, mbank], totalBalance: 32000),
        ),
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(const AccountsRequested()),
    expect: () => [
      const AccountsState(status: AccountsStatus.loading),
      const AccountsState(
        status: AccountsStatus.success,
        accounts: [cash, mbank],
        totalBalance: 32000,
      ),
    ],
  );

  blocTest<AccountsBloc, AccountsState>(
    'AccountAdded saves and reloads',
    build: () {
      when(() => addAccount(any())).thenAnswer((_) async => const Right(unit));
      when(() => getAccounts(any())).thenAnswer(
        (_) async =>
            const Right(AccountsSummary(accounts: [cash], totalBalance: 2500)),
      );
      return buildBloc();
    },
    seed: () => const AccountsState(status: AccountsStatus.success),
    act: (bloc) => bloc.add(
      const AccountAdded(name: 'Cash', type: AccountType.cash, balance: 2500),
    ),
    expect: () => [
      const AccountsState(
        status: AccountsStatus.success,
        accounts: [cash],
        totalBalance: 2500,
      ),
    ],
  );

  blocTest<AccountsBloc, AccountsState>(
    'AccountDeleted shows the failure and keeps the list',
    build: () {
      when(() => deleteAccount(1)).thenAnswer(
        (_) async => const Left(ServerFailure('The account has transactions')),
      );
      return buildBloc();
    },
    seed: () => const AccountsState(
      status: AccountsStatus.success,
      accounts: [cash],
      totalBalance: 2500,
    ),
    act: (bloc) => bloc.add(const AccountDeleted(1)),
    expect: () => [
      const AccountsState(
        status: AccountsStatus.success,
        accounts: [cash],
        totalBalance: 2500,
        errorMessage: 'The account has transactions',
      ),
    ],
  );
}
