import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:cash_compass/features/recurring/domain/usecases/add_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/recurring_rules.dart';
import 'package:cash_compass/features/recurring/domain/usecases/toggle_recurring_payment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRecurringRepository extends Mock implements RecurringRepository {}

const gym = RecurringDraft(
  name: ' Gym ',
  amount: 1500,
  accountId: 2,
  categoryId: 6,
  dayOfMonth: 3,
);

RecurringDraft withDay(int day) => RecurringDraft(
  name: gym.name,
  amount: gym.amount,
  accountId: gym.accountId,
  categoryId: gym.categoryId,
  dayOfMonth: day,
);

void main() {
  late MockRecurringRepository repository;

  setUpAll(() => registerFallbackValue(gym));
  setUp(() => repository = MockRecurringRepository());

  test('checkRecurring trims the name and checks the day', () {
    expect(checkRecurring(gym).getRight().toNullable()!.name, 'Gym');
    expect(
      checkRecurring(withDay(0)).getLeft().toNullable(),
      const ValidationFailure('Choose a day from 1 to 31'),
    );
    expect(checkRecurring(withDay(31)).isRight(), isTrue);
  });

  test('AddRecurringPayment never sends an amount of 0', () async {
    final result = await AddRecurringPayment(repository)(
      const RecurringDraft(
        name: 'Gym',
        amount: 0,
        accountId: 2,
        categoryId: 6,
        dayOfMonth: 3,
      ),
    );

    expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    verifyNever(() => repository.addPayment(any()));
  });

  test('ToggleRecurringPayment pauses by id', () async {
    when(() => repository.setActive(1, isActive: false))
        .thenAnswer((_) async => const Right(unit));

    final result = await ToggleRecurringPayment(repository)(
      const ToggleRecurringParams(id: 1, isActive: false),
    );

    expect(result, const Right<Failure, Unit>(unit));
  });
}
