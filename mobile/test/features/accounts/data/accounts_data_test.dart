import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/accounts/data/datasources/accounts_local_data_source.dart';
import 'package:cash_compass/features/accounts/data/datasources/accounts_remote_data_source.dart';
import 'package:cash_compass/features/accounts/data/models/account_model.dart';
import 'package:cash_compass/features/accounts/data/repositories/accounts_repository_impl.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/memory_store.dart';

class MockRemote extends Mock implements AccountsRemoteDataSource {}

const json = {
  'accounts': [
    {
      'id': 1,
      'name': 'Cash',
      'type': 'cash',
      'currency': 'KGS',
      'balance': 2500,
    },
  ],
  'total_balance': 2500,
};

void main() {
  test('the server JSON becomes AccountsSummary', () {
    final summary = AccountsSummaryModel.fromJson(json).toEntity();
    expect(summary.totalBalance, 2500.0);
    expect(summary.accounts.single.type, AccountType.cash);
    expect(summary.accounts.single.currency, 'KGS');
  });

  test('the repository sends the type as the API word', () async {
    final remote = MockRemote();
    when(
      () => remote.addAccount({
        'name': 'MBank',
        'type': 'card',
        'balance': 100.0,
      }),
    ).thenAnswer((_) async {});

    final result = await AccountsRepositoryImpl(
      remote,
      AccountsLocalDataSourceImpl(MemoryStore()),
    ).addAccount(name: 'MBank', type: AccountType.card, balance: 100);

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('a 409 from the server becomes ServerFailure', () async {
    final remote = MockRemote();
    when(() => remote.deleteAccount(1)).thenThrow(
      const ServerException('The account has transactions', statusCode: 409),
    );

    final result = await AccountsRepositoryImpl(
      remote,
      AccountsLocalDataSourceImpl(MemoryStore()),
    ).deleteAccount(1);

    expect(
      result,
      const Left<Failure, Unit>(ServerFailure('The account has transactions')),
    );
  });

  test('offline the accounts from the last time are shown', () async {
    final remote = MockRemote();
    final repository = AccountsRepositoryImpl(
      remote,
      AccountsLocalDataSourceImpl(MemoryStore()),
    );
    when(remote.getAccounts)
        .thenAnswer((_) async => AccountsSummaryModel.fromJson(json));
    await repository.getAccounts();
    when(remote.getAccounts).thenThrow(const NetworkException());

    final result = await repository.getAccounts();

    expect(result.getRight().toNullable()!.totalBalance, 2500);
  });

  test('offline with nothing saved it is a NetworkFailure', () async {
    final remote = MockRemote();
    when(remote.getAccounts).thenThrow(const NetworkException());

    final result = await AccountsRepositoryImpl(
      remote,
      AccountsLocalDataSourceImpl(MemoryStore()),
    ).getAccounts();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });
}
