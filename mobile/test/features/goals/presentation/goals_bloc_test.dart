import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/goals/domain/entities/goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/add_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/delete_goal.dart';
import 'package:cash_compass/features/goals/domain/usecases/get_goals.dart';
import 'package:cash_compass/features/goals/domain/usecases/update_goal.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetGoals extends Mock implements GetGoals {}

class MockAddGoal extends Mock implements AddGoal {}

class MockUpdateGoal extends Mock implements UpdateGoal {}

class MockDeleteGoal extends Mock implements DeleteGoal {}

const laptop = Goal(
  id: 1,
  name: 'Laptop',
  targetAmount: 400000,
  savedAmount: 100000,
  percent: 25,
  achieved: false,
  monthsLeft: 10,
);
const overview = GoalsOverview(monthlySaving: 30000, goals: [laptop]);
const draft = GoalDraft(name: 'Laptop', targetAmount: 400000, savedAmount: 0);

void main() {
  late MockGetGoals getGoals;
  late MockAddGoal addGoal;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(draft);
  });

  setUp(() {
    getGoals = MockGetGoals();
    addGoal = MockAddGoal();
  });

  GoalsBloc buildBloc() => GoalsBloc(
    getGoals: getGoals,
    addGoal: addGoal,
    updateGoal: MockUpdateGoal(),
    deleteGoal: MockDeleteGoal(),
  );

  blocTest<GoalsBloc, GoalsState>(
    'GoalsRequested loads goals and the saving pace',
    build: () {
      when(() => getGoals(any()))
          .thenAnswer((_) async => const Right(overview));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const GoalsRequested()),
    expect: () => [
      const GoalsState(status: GoalsStatus.loading),
      const GoalsState(
        status: GoalsStatus.success,
        goals: [laptop],
        monthlySaving: 30000,
      ),
    ],
  );

  blocTest<GoalsBloc, GoalsState>(
    'GoalAdded saves and reloads',
    build: () {
      when(() => addGoal(any())).thenAnswer((_) async => const Right(unit));
      when(() => getGoals(any()))
          .thenAnswer((_) async => const Right(overview));
      return buildBloc();
    },
    seed: () => const GoalsState(status: GoalsStatus.success),
    act: (bloc) => bloc.add(const GoalAdded(draft)),
    expect: () => [
      const GoalsState(
        status: GoalsStatus.success,
        goals: [laptop],
        monthlySaving: 30000,
      ),
    ],
    verify: (_) => verify(() => addGoal(draft)).called(1),
  );
}
