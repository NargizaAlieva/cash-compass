import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/add_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/delete_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/get_recurring_payments.dart';
import 'package:cash_compass/features/recurring/domain/usecases/toggle_recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/usecases/update_recurring_payment.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGet extends Mock implements GetRecurringPayments {}

class MockAdd extends Mock implements AddRecurringPayment {}

class MockUpdate extends Mock implements UpdateRecurringPayment {}

class MockToggle extends Mock implements ToggleRecurringPayment {}

class MockDelete extends Mock implements DeleteRecurringPayment {}

final spotify = RecurringPayment(
  id: 1,
  name: 'Spotify',
  amount: 1990,
  accountId: 1,
  categoryId: 9,
  dayOfMonth: 3,
  nextDate: DateTime(2026, 12, 3),
  isActive: true,
);

const draft = RecurringDraft(
  name: 'Spotify',
  amount: 1990,
  accountId: 1,
  categoryId: 9,
  dayOfMonth: 3,
);

final summary = RecurringSummary(
  items: [spotify],
  monthlyTotal: 1990,
  yearlyTotal: 23880,
);

void main() {
  late MockGet getPayments;
  late MockAdd addPayment;
  late MockToggle togglePayment;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(draft);
    registerFallbackValue(const ToggleRecurringParams(id: 0, isActive: true));
  });

  setUp(() {
    getPayments = MockGet();
    addPayment = MockAdd();
    togglePayment = MockToggle();
  });

  RecurringBloc buildBloc() => RecurringBloc(
    getPayments: getPayments,
    addPayment: addPayment,
    updatePayment: MockUpdate(),
    togglePayment: togglePayment,
    deletePayment: MockDelete(),
  );

  blocTest<RecurringBloc, RecurringState>(
    'RecurringRequested loads payments and totals',
    build: () {
      when(() => getPayments(any())).thenAnswer((_) async => Right(summary));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const RecurringRequested()),
    expect: () => [
      const RecurringState(status: RecurringStatus.loading),
      RecurringState(
        status: RecurringStatus.success,
        payments: [spotify],
        monthlyTotal: 1990,
        yearlyTotal: 23880,
      ),
    ],
  );

  blocTest<RecurringBloc, RecurringState>(
    'RecurringAdded saves, reloads and counts a change',
    build: () {
      when(() => addPayment(any())).thenAnswer((_) async => const Right(unit));
      when(() => getPayments(any())).thenAnswer((_) async => Right(summary));
      return buildBloc();
    },
    seed: () => const RecurringState(status: RecurringStatus.success),
    act: (bloc) => bloc.add(const RecurringAdded(draft)),
    expect: () => [
      RecurringState(
        status: RecurringStatus.success,
        payments: [spotify],
        monthlyTotal: 1990,
        yearlyTotal: 23880,
        changeCount: 1,
      ),
    ],
  );

  blocTest<RecurringBloc, RecurringState>(
    'a failure is shown and no change is counted',
    build: () {
      when(() => togglePayment(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('No connection to the server')),
      );
      return buildBloc();
    },
    seed: () => const RecurringState(status: RecurringStatus.success),
    act: (bloc) => bloc.add(const RecurringToggled(1, isActive: false)),
    expect: () => [
      const RecurringState(
        status: RecurringStatus.success,
        errorMessage: 'No connection to the server',
      ),
    ],
  );
}
