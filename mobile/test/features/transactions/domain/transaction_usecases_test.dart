import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/repositories/transactions_repository.dart';
import 'package:cash_compass/features/transactions/domain/usecases/add_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/get_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/transaction_rules.dart';
import 'package:cash_compass/features/transactions/domain/usecases/update_transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionsRepository extends Mock
    implements TransactionsRepository {}

final day = DateTime(2026, 12, 4);

final coffee = TransactionDraft(
  kind: TransactionKind.expense,
  amount: 180,
  accountId: 1,
  categoryId: 3,
  date: day,
  note: '  Coffee  ',
  isImpulsive: true,
);

Failure? failureOf(Either<ValidationFailure, TransactionDraft> result) =>
    result.getLeft().toNullable();

void main() {
  late MockTransactionsRepository repository;

  setUpAll(() => registerFallbackValue(coffee));
  setUp(() => repository = MockTransactionsRepository());

  group('checkTransaction', () {
    test('the amount must be above 0', () {
      expect(
        failureOf(checkTransaction(coffee.copyWithAmount(0))),
        const ValidationFailure('Enter an amount greater than 0'),
      );
      expect(
        failureOf(checkTransaction(coffee.copyWithAmount(-5))),
        isA<ValidationFailure>(),
      );
    });

    test('the amount has at most 2 digits after the point', () {
      expect(
        failureOf(checkTransaction(coffee.copyWithAmount(180.505))),
        const ValidationFailure('Use at most 2 digits after the point'),
      );
      expect(failureOf(checkTransaction(coffee.copyWithAmount(180.5))), isNull);
    });

    test('income and expenses need a category', () {
      final noCategory = coffee.copyWith(categoryId: () => null);
      expect(
        failureOf(checkTransaction(noCategory)),
        const ValidationFailure('Choose a category'),
      );
    });

    test('a transfer needs another account', () {
      final transfer = TransactionDraft(
        kind: TransactionKind.transfer,
        amount: 1500,
        accountId: 1,
        date: day,
      );
      expect(
        failureOf(checkTransaction(transfer)),
        const ValidationFailure('Choose an account to transfer to'),
      );
      expect(
        failureOf(checkTransaction(transfer.copyWith(toAccountId: () => 1))),
        const ValidationFailure('Choose a different account'),
      );
    });

    test('a transfer loses its category and is never impulsive', () {
      final transfer = TransactionDraft(
        kind: TransactionKind.transfer,
        amount: 1500,
        accountId: 1,
        toAccountId: 3,
        categoryId: 5,
        date: day,
        isImpulsive: true,
      );
      final checked = checkTransaction(transfer).getRight().toNullable()!;
      expect(checked.categoryId, isNull);
      expect(checked.isImpulsive, isFalse);
    });

    test('income is never impulsive, the note is trimmed', () {
      final income = coffee
          .copyWith(note: ' Salary ')
          .copyWithKind(TransactionKind.income);
      final checked = checkTransaction(income).getRight().toNullable()!;
      expect(checked.isImpulsive, isFalse);
      expect(checked.note, 'Salary');
    });

    test('a note longer than 200 characters is refused', () {
      expect(
        failureOf(checkTransaction(coffee.copyWith(note: 'x' * 201))),
        isA<ValidationFailure>(),
      );
    });
  });

  group('AddTransaction', () {
    test('saves the cleaned draft', () async {
      when(() => repository.addTransaction(any()))
          .thenAnswer((_) async => const Right(unit));

      final result = await AddTransaction(repository)(coffee);

      expect(result, const Right<Failure, Unit>(unit));
      final saved =
          verify(() => repository.addTransaction(captureAny())).captured.single
              as TransactionDraft;
      expect(saved.note, 'Coffee');
      expect(saved.isImpulsive, isTrue);
    });

    test('a broken rule never reaches the server', () async {
      final result = await AddTransaction(repository)(coffee.copyWithAmount(0));

      expect(result.isLeft(), isTrue);
      verifyNever(() => repository.addTransaction(any()));
    });
  });

  group('UpdateTransaction', () {
    test('checks the same rules and saves by id', () async {
      when(() => repository.updateTransaction(7, any()))
          .thenAnswer((_) async => const Right(unit));

      final bad = await UpdateTransaction(repository)(
        UpdateTransactionParams(7, coffee.copyWith(categoryId: () => null)),
      );
      final good = await UpdateTransaction(repository)(
        UpdateTransactionParams(7, coffee),
      );

      expect(bad.isLeft(), isTrue);
      expect(good, const Right<Failure, Unit>(unit));
      verify(() => repository.updateTransaction(7, any())).called(1);
    });
  });

  test(
    'GetTransactions and DeleteTransaction pass the repository result',
    () async {
      when(() => repository.getTransactions())
          .thenAnswer((_) async => const Left(NetworkFailure('offline')));
      when(() => repository.deleteTransaction(4))
          .thenAnswer((_) async => const Right(unit));

      expect(
        await GetTransactions(repository)(const NoParams()),
        const Left<Failure, List<Transaction>>(NetworkFailure('offline')),
      );
      expect(
        await DeleteTransaction(repository)(4),
        const Right<Failure, Unit>(unit),
      );
    },
  );
}

extension on TransactionDraft {
  TransactionDraft copyWithAmount(double amount) => TransactionDraft(
    kind: kind,
    amount: amount,
    accountId: accountId,
    toAccountId: toAccountId,
    categoryId: categoryId,
    date: date,
    note: note,
    isImpulsive: isImpulsive,
  );

  TransactionDraft copyWithKind(TransactionKind kind) => TransactionDraft(
    kind: kind,
    amount: amount,
    accountId: accountId,
    toAccountId: toAccountId,
    categoryId: categoryId,
    date: date,
    note: note,
    isImpulsive: isImpulsive,
  );
}
