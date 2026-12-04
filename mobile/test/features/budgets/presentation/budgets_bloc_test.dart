import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/budgets/domain/entities/budget.dart';
import 'package:cash_compass/features/budgets/domain/usecases/get_budgets.dart';
import 'package:cash_compass/features/budgets/domain/usecases/remove_budget_limit.dart';
import 'package:cash_compass/features/budgets/domain/usecases/set_budget_limit.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetBudgets extends Mock implements GetBudgets {}

class MockSetBudgetLimit extends Mock implements SetBudgetLimit {}

class MockRemoveBudgetLimit extends Mock implements RemoveBudgetLimit {}

const food = BudgetStatus(
  categoryId: 1,
  limitAmount: 5000,
  spent: 4500,
  remaining: 500,
  percent: 90,
  level: BudgetLevel.warning,
);
const transport = BudgetStatus(
  categoryId: 3,
  limitAmount: 1500,
  spent: 300,
  remaining: 1200,
  percent: 20,
  level: BudgetLevel.ok,
);

BudgetsOverview overviewOf(List<BudgetStatus> items) => BudgetsOverview(
  month: '2026-12',
  items: items,
  totalLimit: 0,
  totalSpent: 0,
);

void main() {
  late MockGetBudgets getBudgets;
  late MockSetBudgetLimit setLimit;
  late MockRemoveBudgetLimit removeLimit;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const SetBudgetLimitParams(categoryId: 0, amount: 0));
  });

  setUp(() {
    getBudgets = MockGetBudgets();
    setLimit = MockSetBudgetLimit();
    removeLimit = MockRemoveBudgetLimit();
  });

  BudgetsBloc buildBloc() => BudgetsBloc(
    getBudgets: getBudgets,
    setBudgetLimit: setLimit,
    removeBudgetLimit: removeLimit,
  );

  test('state helpers find a limit and the alerts', () {
    const state = BudgetsState(items: [food, transport]);
    expect(state.forCategory(3), transport);
    expect(state.forCategory(99), isNull);
    expect(state.alerts, [food]);
  });

  blocTest<BudgetsBloc, BudgetsState>(
    'BudgetsRequested loads the limits',
    build: () {
      when(() => getBudgets(any()))
          .thenAnswer((_) async => Right(overviewOf([food, transport])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const BudgetsRequested()),
    expect: () => [
      const BudgetsState(status: BudgetsStatus.loading),
      const BudgetsState(
        status: BudgetsStatus.success,
        items: [food, transport],
      ),
    ],
  );

  blocTest<BudgetsBloc, BudgetsState>(
    'BudgetLimitSet shows a refused limit and does not reload',
    build: () {
      when(() => setLimit(any())).thenAnswer(
        (_) async =>
            const Left(ValidationFailure('Enter a limit greater than 0')),
      );
      return buildBloc();
    },
    seed: () => const BudgetsState(status: BudgetsStatus.success),
    act: (bloc) => bloc.add(const BudgetLimitSet(categoryId: 1, amount: 0)),
    expect: () => [
      const BudgetsState(
        status: BudgetsStatus.success,
        errorMessage: 'Enter a limit greater than 0',
      ),
    ],
    verify: (_) => verifyNever(() => getBudgets(any())),
  );

  blocTest<BudgetsBloc, BudgetsState>(
    'BudgetLimitRemoved removes and reloads',
    build: () {
      when(() => removeLimit(1)).thenAnswer((_) async => const Right(unit));
      when(() => getBudgets(any()))
          .thenAnswer((_) async => Right(overviewOf([transport])));
      return buildBloc();
    },
    seed: () => const BudgetsState(
      status: BudgetsStatus.success,
      items: [food, transport],
    ),
    act: (bloc) => bloc.add(const BudgetLimitRemoved(1)),
    expect: () => [
      const BudgetsState(status: BudgetsStatus.success, items: [transport]),
    ],
  );
}
