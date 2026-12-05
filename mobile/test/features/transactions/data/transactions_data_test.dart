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

const transferJson = {
  'id': 7,
  'kind': 'transfer',
  'amount': 5000,
  'account_id': 1,
  'to_account_id': 2,
  'category_id': null,
  'date': '2026-11-10',
  'note': '',
  'is_impulsive': false,
};

void main() {
  setUpAll(
    () => registerFallbackValue(
      TransactionDraftModel(
        TransactionDraft(
          kind: TransactionKind.expense,
          amount: 1,
          accountId: 1,
          date: DateTime(2026),
        ),
      ),
    ),
  );

  group('models', () {
    test('the server JSON becomes the domain entity', () {
      final transaction = TransactionModel.fromJson(transferJson).toEntity();
      expect(transaction.kind, TransactionKind.transfer);
      expect(transaction.amount, 5000.0);
      expect(transaction.toAccountId, 2);
      expect(transaction.date, DateTime(2026, 11, 10));
    });

    test('a draft is sent with the date as yyyy-MM-dd', () {
      final draft = TransactionDraft(
        kind: TransactionKind.expense,
        amount: 99.5,
        accountId: 1,
        categoryId: 3,
        date: DateTime(2026, 3, 7),
        isImpulsive: true,
      );
      expect(TransactionDraftModel(draft).toJson(), {
        'kind': 'expense',
        'amount': 99.5,
        'account_id': 1,
        'to_account_id': null,
        'category_id': 3,
        'date': '2026-03-07',
        'note': '',
        'is_impulsive': true,
      });
    });
  });

  group('TransactionsRepositoryImpl', () {
    late MockRemoteDataSource remote;
    late TransactionsRepositoryImpl repository;

    setUp(() {
      remote = MockRemoteDataSource();
      repository = TransactionsRepositoryImpl(
        remote,
        TransactionsLocalDataSourceImpl(MemoryStore()),
      );
    });

    test('returns entities, newest 200 by default', () async {
      when(() => remote.getTransactions(limit: 200))
          .thenAnswer((_) async => [TransactionModel.fromJson(transferJson)]);

      final result = await repository.getTransactions();

      expect(result.getRight().toNullable()!.transactions.single.id, 7);
    });

    test('a server error becomes ServerFailure with its text', () async {
      when(
        () => remote.addTransaction(any()),
      ).thenThrow(const ServerException('Account not found', statusCode: 404));

      final result = await repository.addTransaction(
        TransactionDraft(
          kind: TransactionKind.expense,
          amount: 180,
          accountId: 99,
          categoryId: 3,
          date: DateTime(2026, 12, 4),
        ),
      );

      expect(
        result,
        const Left<Failure, Unit>(ServerFailure('Account not found')),
      );
    });

    test('no connection becomes NetworkFailure', () async {
      when(() => remote.deleteTransaction(1))
          .thenThrow(const NetworkException());

      final result = await repository.deleteTransaction(1);

      expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    });
  });
}
