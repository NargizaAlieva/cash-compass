import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/assistant/domain/usecases/get_month_advice.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_transaction.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockSuggestTransaction extends Mock implements SuggestTransaction {}

class MockGetMonthAdvice extends Mock implements GetMonthAdvice {}

void main() {
  late MockSuggestTransaction suggestTransaction;
  late MockGetMonthAdvice getMonthAdvice;

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  setUp(() {
    suggestTransaction = MockSuggestTransaction();
    getMonthAdvice = MockGetMonthAdvice();
  });

  blocTest<QuickAddBloc, QuickAddState>(
    'a phrase becomes a suggestion',
    build: () {
      when(() => suggestTransaction('coffee 180 yesterday'))
          .thenAnswer((_) async => Right(coffee));
      return QuickAddBloc(suggestTransaction: suggestTransaction);
    },
    act: (bloc) => bloc.add(const QuickAddSubmitted('coffee 180 yesterday')),
    expect: () => [
      const QuickAddState(status: QuickAddStatus.thinking),
      QuickAddState(status: QuickAddStatus.ready, suggestion: coffee),
    ],
  );

  blocTest<QuickAddBloc, QuickAddState>(
    'an error lets the user fix the phrase',
    build: () {
      when(() => suggestTransaction(any())).thenAnswer(
        (_) async => const Left(ValidationFailure('Write what you spent')),
      );
      return QuickAddBloc(suggestTransaction: suggestTransaction);
    },
    act: (bloc) => bloc.add(const QuickAddSubmitted('')),
    expect: () => [
      const QuickAddState(status: QuickAddStatus.thinking),
      const QuickAddState(errorMessage: 'Write what you spent'),
    ],
  );

  blocTest<MonthAdviceBloc, MonthAdviceState>(
    'advice is loaded when asked',
    build: () {
      when(() => getMonthAdvice(any()))
          .thenAnswer((_) async => const Right(decemberAdvice));
      return MonthAdviceBloc(getMonthAdvice: getMonthAdvice);
    },
    act: (bloc) => bloc.add(MonthAdviceRequested(DateTime(2026, 12))),
    expect: () => [
      const MonthAdviceState(status: MonthAdviceStatus.loading),
      const MonthAdviceState(
        status: MonthAdviceStatus.ready,
        advice: decemberAdvice,
      ),
    ],
  );

  blocTest<MonthAdviceBloc, MonthAdviceState>(
    'a failed request keeps the old advice and says why',
    build: () {
      when(() => getMonthAdvice(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('No connection to the server')),
      );
      return MonthAdviceBloc(getMonthAdvice: getMonthAdvice);
    },
    seed: () => const MonthAdviceState(
      status: MonthAdviceStatus.ready,
      advice: decemberAdvice,
    ),
    act: (bloc) => bloc.add(MonthAdviceRequested(DateTime(2026, 12))),
    expect: () => [
      const MonthAdviceState(
        status: MonthAdviceStatus.loading,
        advice: decemberAdvice,
      ),
      const MonthAdviceState(
        advice: decemberAdvice,
        errorMessage: 'No connection to the server',
      ),
    ],
  );

  test('advice of another month is not shown', () {
    const state = MonthAdviceState(advice: decemberAdvice);
    expect(state.adviceFor(DateTime(2026, 12)), decemberAdvice);
    expect(state.adviceFor(DateTime(2026, 11)), isNull);
  });
}
