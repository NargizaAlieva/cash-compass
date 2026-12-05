import 'dart:async';

import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_local_data_source.dart';
import 'package:cash_compass/features/transactions/data/datasources/transactions_remote_data_source.dart';
import 'package:cash_compass/features/transactions/data/models/transaction_model.dart';
import 'package:cash_compass/features/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/memory_store.dart';

class MockRemoteDataSource extends Mock
    implements TransactionsRemoteDataSource {}

const lunchJson = {
  'id': 5,
  'kind': 'expense',
  'amount': 250,
  'account_id': 1,
  'to_account_id': null,
  'category_id': 1,
  'date': '2026-12-03',
  'note': 'Lunch',
  'is_impulsive': false,
  'recurring_payment_id': null,
};

TransactionDraft taxi(double amount, {int day = 4}) => TransactionDraft(
  kind: TransactionKind.expense,
  amount: amount,
  accountId: 1,
  categoryId: 3,
  date: DateTime(2026, 12, day),
  note: 'Taxi',
);

void main() {
  late MockRemoteDataSource remote;
  late MemoryStore store;
  late TransactionsRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(TransactionDraftModel(taxi(1))));

  setUp(() {
    remote = MockRemoteDataSource();
    store = MemoryStore();
    repository = TransactionsRepositoryImpl(
      remote,
      TransactionsLocalDataSourceImpl(store),
    );
  });

  void serverHas(List<Map<String, dynamic>> rows) => when(
    () => remote.getTransactions(limit: 200),
  ).thenAnswer((_) async => [for (final row in rows) TransactionModel(row)]);

  void noInternet() {
    when(() => remote.getTransactions(limit: any(named: 'limit')))
        .thenThrow(const NetworkException());
    when(() => remote.addTransaction(any()))
        .thenThrow(const NetworkException());
  }

  Future<TransactionsSnapshot> load() async =>
      (await repository.getTransactions()).getRight().toNullable()!;

  test('without internet the history from the last time is shown', () async {
    serverHas([lunchJson]);
    await load();
    noInternet();

    final snapshot = await load();

    expect(snapshot.isOffline, isTrue);
    expect(snapshot.transactions.single.note, 'Lunch');
  });

  test('without internet and nothing saved it is a NetworkFailure', () async {
    noInternet();

    final result = await repository.getTransactions();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
  });

  test('a transaction added offline waits on the device', () async {
    serverHas([lunchJson]);
    await load();
    noInternet();

    final added = await repository.addTransaction(taxi(180));
    final snapshot = await load();

    expect(added, const Right<Failure, Unit>(unit));
    final first = snapshot.transactions.first;
    expect((first.id, first.amount, first.isPending), (-1, 180.0, true));
    expect(snapshot.pendingCount, 1);
    expect(snapshot.transactions.last.note, 'Lunch');
  });

  test('a pending transaction can be changed and deleted offline', () async {
    noInternet();
    await repository.addTransaction(taxi(180));
    await repository.addTransaction(taxi(90));

    await repository.updateTransaction(-1, taxi(200));
    await repository.deleteTransaction(-2);
    final snapshot = await load();

    expect(snapshot.transactions.single.amount, 200);
    verifyNever(() => remote.updateTransaction(any(), any()));
    verifyNever(() => remote.deleteTransaction(any()));
  });

  test('sync sends the oldest first and empties the queue', () async {
    noInternet();
    await repository.addTransaction(taxi(180));
    await repository.addTransaction(taxi(90));
    final sent = <double>[];
    when(() => remote.addTransaction(any())).thenAnswer((call) async {
      sent.add(
        (call.positionalArguments.single as TransactionDraftModel).draft.amount,
      );
    });
    serverHas([lunchJson]);

    final result = await repository.syncPending();

    expect(result, const Right<Failure, int>(2));
    expect(sent, [180, 90]);
    final snapshot = await load();
    expect((snapshot.pendingCount, snapshot.isOffline), (0, false));
  });

  test('when the internet drops again the rest waits', () async {
    noInternet();
    await repository.addTransaction(taxi(180));
    await repository.addTransaction(taxi(90));
    var calls = 0;
    when(() => remote.addTransaction(any())).thenAnswer((_) async {
      if (++calls == 2) {
        throw const NetworkException();
      }
    });

    final result = await repository.syncPending();

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    final snapshot = await load();
    expect(snapshot.transactions.single.amount, 90);
  });

  test(
    'a refused transaction keeps the reason and is not sent again',
    () async {
      noInternet();
      await repository.addTransaction(taxi(180));
      clearInteractions(remote);
      when(
        () => remote.addTransaction(any()),
      ).thenThrow(const ServerException('Category not found', statusCode: 404));

      expect(await repository.syncPending(), const Right<Failure, int>(0));
      expect(await repository.syncPending(), const Right<Failure, int>(0));

      verify(() => remote.addTransaction(any())).called(1);
      final pending = (await load()).transactions.single;
      expect(pending.syncError, 'Category not found');

      await repository.updateTransaction(pending.id, taxi(180));
      when(() => remote.addTransaction(any())).thenAnswer((_) async {});
      expect(await repository.syncPending(), const Right<Failure, int>(1));
    },
  );

  test('two syncs at the same time send each transaction once', () async {
    noInternet();
    await repository.addTransaction(taxi(180));
    clearInteractions(remote);
    final answer = Completer<void>();
    when(() => remote.addTransaction(any())).thenAnswer((_) => answer.future);

    final first = repository.syncPending();
    final second = repository.syncPending();
    answer.complete();

    expect(await first, const Right<Failure, int>(1));
    expect(await second, const Right<Failure, int>(1));
    verify(() => remote.addTransaction(any())).called(1);
  });

  test('pending and saved are ordered by date, newest first', () async {
    serverHas([lunchJson]);
    await load();
    noInternet();
    await repository.addTransaction(taxi(180, day: 2));
    await repository.addTransaction(taxi(90, day: 4));

    final days = [for (final t in (await load()).transactions) t.date.day];

    expect(days, [4, 3, 2]);
  });
}
