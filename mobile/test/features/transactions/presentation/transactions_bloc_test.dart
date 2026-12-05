import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/add_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:cash_compass/features/transactions/domain/usecases/get_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/sync_pending_transactions.dart';
import 'package:cash_compass/features/transactions/domain/usecases/update_transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetTransactions extends Mock implements GetTransactions {}

class MockAddTransaction extends Mock implements AddTransaction {}

class MockUpdateTransaction extends Mock implements UpdateTransaction {}

class MockDeleteTransaction extends Mock implements DeleteTransaction {}

class MockSyncPending extends Mock implements SyncPendingTransactions {}

final lunch = Transaction(
  id: 1,
  kind: TransactionKind.expense,
  amount: 2500,
  accountId: 1,
  categoryId: 1,
  date: DateTime(2026, 11, 10),
  note: 'Lunch',
  isImpulsive: true,
);
final stipend = Transaction(
  id: 2,
  kind: TransactionKind.income,
  amount: 45000,
  accountId: 1,
  categoryId: 11,
  date: DateTime(2026, 11, 5),
);
final draft = TransactionDraft(
  kind: TransactionKind.expense,
  amount: 2500,
  accountId: 1,
  categoryId: 1,
  date: DateTime(2026, 11, 10),
);

void main() {
  late MockGetTransactions getTransactions;
  late MockAddTransaction addTransaction;
  late MockUpdateTransaction updateTransaction;
  late MockDeleteTransaction deleteTransaction;
  late MockSyncPending syncPending;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(draft);
  });

  setUp(() {
    getTransactions = MockGetTransactions();
    addTransaction = MockAddTransaction();
    updateTransaction = MockUpdateTransaction();
    deleteTransaction = MockDeleteTransaction();
    syncPending = MockSyncPending();
    when(() => syncPending(any())).thenAnswer((_) async => const Right(0));
  });

  TransactionsBloc buildBloc() => TransactionsBloc(
    getTransactions: getTransactions,
    addTransaction: addTransaction,
    updateTransaction: updateTransaction,
    deleteTransaction: deleteTransaction,
    syncPending: syncPending,
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionsRequested loads transactions',
    build: () {
      when(() => getTransactions(any()))
          .thenAnswer((_) async => Right(TransactionsSnapshot(transactions: [lunch, stipend])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const TransactionsRequested()),
    expect: () => [
      const TransactionsState(status: TransactionsStatus.loading),
      TransactionsState(
        status: TransactionsStatus.success,
        transactions: [lunch, stipend],
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionAdded saves, reloads and increases changeCount',
    build: () {
      when(() => addTransaction(any()))
          .thenAnswer((_) async => const Right(unit));
      when(() => getTransactions(any()))
          .thenAnswer((_) async => Right(TransactionsSnapshot(transactions: [lunch])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(TransactionAdded(draft)),
    expect: () => [
      const TransactionsState(),
      TransactionsState(
        status: TransactionsStatus.success,
        transactions: [lunch],
        changeCount: 1,
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionsImported reloads and tells the other Blocs about it',
    build: () {
      when(() => getTransactions(any()))
          .thenAnswer((_) async => Right(TransactionsSnapshot(transactions: [lunch])));
      return buildBloc();
    },
    seed: () => const TransactionsState(status: TransactionsStatus.success),
    act: (bloc) => bloc.add(const TransactionsImported()),
    expect: () => [
      TransactionsState(
        status: TransactionsStatus.success,
        transactions: [lunch],
        changeCount: 1,
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'a failed TransactionAdded shows the message and does not count a change',
    build: () {
      when(() => addTransaction(any())).thenAnswer(
        (_) async => const Left(ValidationFailure('Choose a category')),
      );
      return buildBloc();
    },
    seed: () => TransactionsState(
      status: TransactionsStatus.success,
      transactions: [lunch],
    ),
    act: (bloc) => bloc.add(TransactionAdded(draft)),
    expect: () => [
      TransactionsState(
        status: TransactionsStatus.success,
        transactions: [lunch],
        errorMessage: 'Choose a category',
      ),
    ],
    verify: (_) => verifyNever(() => getTransactions(any())),
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionUpdated sends the id with the draft',
    build: () {
      when(() => updateTransaction(UpdateTransactionParams(1, draft)))
          .thenAnswer((_) async => const Right(unit));
      when(() => getTransactions(any()))
          .thenAnswer((_) async => Right(TransactionsSnapshot(transactions: [lunch])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(TransactionUpdated(1, draft)),
    expect: () => [
      const TransactionsState(),
      TransactionsState(
        status: TransactionsStatus.success,
        transactions: [lunch],
        changeCount: 1,
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionDeleted deletes and reloads',
    build: () {
      when(() => deleteTransaction(1))
          .thenAnswer((_) async => const Right(unit));
      when(() => getTransactions(any()))
          .thenAnswer((_) async => Right(TransactionsSnapshot(transactions: [stipend])));
      return buildBloc();
    },
    seed: () => TransactionsState(
      status: TransactionsStatus.success,
      transactions: [lunch, stipend],
    ),
    act: (bloc) => bloc.add(const TransactionDeleted(1)),
    expect: () => [
      TransactionsState(
        status: TransactionsStatus.success,
        transactions: [stipend],
        changeCount: 1,
      ),
    ],
  );

  blocTest<TransactionsBloc, TransactionsState>(
    'TransactionsFilterChanged filters on the phone without a request',
    build: buildBloc,
    seed: () => TransactionsState(
      status: TransactionsStatus.success,
      transactions: [lunch, stipend],
    ),
    act: (bloc) =>
        bloc.add(const TransactionsFilterChanged(TransactionKind.income)),
    verify: (bloc) {
      expect(bloc.state.visibleTransactions, [stipend]);
      verifyNever(() => getTransactions(any()));
    },
  );

  group('offline', () {
    final pendingTaxi = Transaction(
      id: -1,
      kind: TransactionKind.expense,
      amount: 250,
      accountId: 1,
      categoryId: 3,
      date: DateTime(2026, 11, 11),
      isPending: true,
    );

    blocTest<TransactionsBloc, TransactionsState>(
      'a transaction added offline is shown as pending, other screens wait',
      build: () {
        when(() => addTransaction(any()))
            .thenAnswer((_) async => const Right(unit));
        when(() => getTransactions(any())).thenAnswer(
          (_) async => Right(
            TransactionsSnapshot(
              transactions: [pendingTaxi, lunch],
              isOffline: true,
            ),
          ),
        );
        return buildBloc();
      },
      seed: () => TransactionsState(
        status: TransactionsStatus.success,
        transactions: [lunch],
      ),
      act: (bloc) => bloc.add(TransactionAdded(draft)),
      expect: () => [
        TransactionsState(
          status: TransactionsStatus.success,
          transactions: [pendingTaxi, lunch],
          isOffline: true,
        ),
      ],
      verify: (bloc) => expect(bloc.state.pendingCount, 1),
    );

    blocTest<TransactionsBloc, TransactionsState>(
      'sent offline transactions make the other screens reload',
      build: () {
        when(() => syncPending(any())).thenAnswer((_) async => const Right(2));
        when(() => getTransactions(any())).thenAnswer(
          (_) async => Right(TransactionsSnapshot(transactions: [lunch])),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TransactionsRequested()),
      expect: () => [
        const TransactionsState(status: TransactionsStatus.loading),
        TransactionsState(
          status: TransactionsStatus.success,
          transactions: [lunch],
          changeCount: 1,
        ),
      ],
    );

    blocTest<TransactionsBloc, TransactionsState>(
      'a failed sync does not stop loading the saved history',
      build: () {
        when(() => syncPending(any())).thenAnswer(
          (_) async => const Left(NetworkFailure('No connection')),
        );
        when(() => getTransactions(any())).thenAnswer(
          (_) async => Right(
            TransactionsSnapshot(transactions: [lunch], isOffline: true),
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const TransactionsRequested()),
      expect: () => [
        const TransactionsState(status: TransactionsStatus.loading),
        TransactionsState(
          status: TransactionsStatus.success,
          transactions: [lunch],
          isOffline: true,
        ),
      ],
    );
  });
}
