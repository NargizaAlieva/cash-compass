import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/features/transactions/presentation/widgets/offline_banner.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction pending(int id, {String? error}) => Transaction(
  id: id,
  kind: TransactionKind.expense,
  amount: 100,
  accountId: 1,
  date: DateTime(2026, 12, 4),
  isPending: true,
  syncError: error,
);

void main() {
  test('nothing to say when everything is on the server', () {
    expect(OfflineBanner.message(const TransactionsState()), isNull);
  });

  test('offline with transactions waiting', () {
    final state = TransactionsState(
      transactions: [pending(-1), pending(-2)],
      isOffline: true,
    );
    expect(
      OfflineBanner.message(state),
      'Offline: showing data from the last time. '
      '2 transactions will be sent when you are back online.',
    );
  });

  test('online with one refused transaction', () {
    final state = TransactionsState(
      transactions: [pending(-1, error: 'Category not found')],
    );
    expect(
      OfflineBanner.message(state),
      '1 transaction could not be saved: tap to fix.',
    );
  });
}
