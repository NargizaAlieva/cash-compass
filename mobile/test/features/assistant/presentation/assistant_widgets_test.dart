import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/pages/quick_add_screen.dart';
import 'package:cash_compass/features/assistant/presentation/widgets/month_advice_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockQuickAddBloc extends MockBloc<QuickAddEvent, QuickAddState>
    implements QuickAddBloc {}

class MockMonthAdviceBloc extends MockBloc<MonthAdviceEvent, MonthAdviceState>
    implements MonthAdviceBloc {}

void main() {
  setUpAll(() => registerFallbackValue(MonthAdviceRequested(DateTime(2026))));

  group('QuickAddScreen', () {
    late MockQuickAddBloc bloc;

    setUp(() {
      bloc = MockQuickAddBloc();
      when(() => bloc.state).thenReturn(const QuickAddState());
    });

    Future<void> pump(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<QuickAddBloc>.value(
          value: bloc,
          child: const QuickAddScreen(),
        ),
      ),
    );

    testWidgets('sends what the user wrote', (tester) async {
      await pump(tester);

      await tester.enterText(find.byType(TextField), 'coffee 180 yesterday');
      await tester.tap(find.text('Fill the form'));

      verify(() => bloc.add(const QuickAddSubmitted('coffee 180 yesterday')))
          .called(1);
    });

    testWidgets('shows the error under the field', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(const QuickAddState(errorMessage: 'Write what you spent'));
      await pump(tester);

      expect(find.text('Write what you spent'), findsOneWidget);
    });
  });

  group('MonthAdviceCard', () {
    late MockMonthAdviceBloc bloc;

    setUp(() => bloc = MockMonthAdviceBloc());

    Future<void> pump(WidgetTester tester, DateTime month) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<MonthAdviceBloc>.value(
            value: bloc,
            child: MonthAdviceCard(month: month),
          ),
        ),
      ),
    );

    testWidgets('advice is asked for only with the button', (tester) async {
      when(() => bloc.state).thenReturn(const MonthAdviceState());
      await pump(tester, DateTime(2026, 12));

      verifyNever(() => bloc.add(any()));
      await tester.tap(find.text('Get advice'));

      verify(() => bloc.add(MonthAdviceRequested(DateTime(2026, 12))))
          .called(1);
    });

    testWidgets('shows the tips and who wrote them', (tester) async {
      when(() => bloc.state).thenReturn(
        const MonthAdviceState(
          status: MonthAdviceStatus.ready,
          advice: decemberAdvice,
        ),
      );
      await pump(tester, DateTime(2026, 12));

      expect(find.text(decemberAdvice.summary), findsOneWidget);
      expect(find.text(decemberAdvice.tips.single), findsOneWidget);
      expect(find.text('by simple rules'), findsOneWidget);
      expect(find.text('Ask again'), findsOneWidget);
    });

    testWidgets('advice of another month is hidden', (tester) async {
      when(() => bloc.state)
          .thenReturn(const MonthAdviceState(advice: decemberAdvice));
      await pump(tester, DateTime(2026, 11));

      expect(find.text(decemberAdvice.summary), findsNothing);
      expect(find.text('Get advice'), findsOneWidget);
    });
  });
}
