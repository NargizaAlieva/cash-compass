import 'package:cash_compass/features/recurring/data/datasources/recurring_remote_data_source.dart';
import 'package:cash_compass/features/recurring/data/models/recurring_payment_model.dart';
import 'package:cash_compass/features/recurring/data/repositories/recurring_repository_impl.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/transactions/data/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements RecurringRemoteDataSource {}

void main() {
  test('models read and write the server format', () {
    final summary = RecurringSummaryModel.fromJson({
      'items': [
        {
          'id': 1,
          'name': 'Spotify',
          'amount': 1990,
          'account_id': 1,
          'category_id': 9,
          'day_of_month': 3,
          'next_date': '2026-12-03',
          'is_active': true,
        },
      ],
      'monthly_total': 1990,
      'yearly_total': 23880,
    }).toEntity();
    expect(summary.items.single.nextDate, DateTime(2026, 12, 3));
    expect(summary.yearlyTotal, 23880.0);

    expect(
      recurringDraftToJson(
        const RecurringDraft(
          name: 'Spotify',
          amount: 1990,
          accountId: 1,
          categoryId: 9,
          dayOfMonth: 3,
        ),
      ),
      {
        'name': 'Spotify',
        'amount': 1990.0,
        'account_id': 1,
        'category_id': 9,
        'day_of_month': 3,
      },
    );
  });

  test('an expense created from a payment remembers it', () {
    final transaction = TransactionModel.fromJson({
      'id': 5,
      'kind': 'expense',
      'amount': 1990,
      'account_id': 1,
      'to_account_id': null,
      'category_id': 9,
      'date': '2026-11-03',
      'note': 'Spotify',
      'is_impulsive': false,
      'recurring_payment_id': 1,
    }).toEntity();
    expect(transaction.recurringPaymentId, 1);
  });

  test('pausing sends only is_active', () async {
    final remote = MockRemote();
    when(() => remote.updatePayment(1, {'is_active': false}))
        .thenAnswer((_) async {});

    final result = await RecurringRepositoryImpl(remote)
        .setActive(1, isActive: false);

    expect(result.isRight(), isTrue);
    verify(() => remote.updatePayment(1, {'is_active': false})).called(1);
  });
}
