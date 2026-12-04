import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_bloc.dart';
import 'package:cash_compass/features/stipend/data/models/stipend_allowance_model.dart';
import 'package:cash_compass/features/stipend/domain/usecases/get_stipend_allowance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetStipendAllowance extends Mock implements GetStipendAllowance {}

final allowance = StipendAllowanceModel.fromJson({
  'configured': true,
  'stipend_day': 25,
  'next_stipend_date': '2026-11-25',
  'days_left': 13,
  'balance': 45000,
  'daily_allowance': 3461.54,
  'spent_today': 1000,
  'left_today': 2461.54,
}).toEntity();

void main() {
  group('StipendAllowanceModel', () {
    test('reads a configured allowance', () {
      expect(allowance.configured, isTrue);
      expect(allowance.nextStipendDate, DateTime(2026, 11, 25));
      expect(allowance.daysLeft, 13);
      expect(allowance.leftToday, 2461.54);
    });

    test('reads a not configured allowance with nulls', () {
      final empty = StipendAllowanceModel.fromJson({
        'configured': false,
        'stipend_day': null,
        'next_stipend_date': null,
        'days_left': null,
        'balance': null,
        'daily_allowance': null,
        'spent_today': null,
        'left_today': null,
      }).toEntity();
      expect(empty.configured, isFalse);
      expect(empty.nextStipendDate, isNull);
    });
  });

  group('StipendBloc', () {
    late MockGetStipendAllowance getAllowance;

    setUpAll(() => registerFallbackValue(const NoParams()));
    setUp(() => getAllowance = MockGetStipendAllowance());

    blocTest<StipendBloc, StipendState>(
      'StipendRequested loads the allowance',
      build: () {
        when(() => getAllowance(any()))
            .thenAnswer((_) async => Right(allowance));
        return StipendBloc(getAllowance: getAllowance);
      },
      act: (bloc) => bloc.add(const StipendRequested()),
      expect: () => [
        const StipendState(status: StipendStatus.loading),
        StipendState(status: StipendStatus.success, allowance: allowance),
      ],
    );

    blocTest<StipendBloc, StipendState>(
      'keeps the old allowance on the screen when reload fails',
      build: () {
        when(() => getAllowance(any())).thenAnswer(
          (_) async =>
              const Left(NetworkFailure('No connection to the server')),
        );
        return StipendBloc(getAllowance: getAllowance);
      },
      seed: () =>
          StipendState(status: StipendStatus.success, allowance: allowance),
      act: (bloc) => bloc.add(const StipendRequested()),
      expect: () => [
        StipendState(status: StipendStatus.loading, allowance: allowance),
        StipendState(
          status: StipendStatus.failure,
          allowance: allowance,
          errorMessage: 'No connection to the server',
        ),
      ],
    );
  });
}
