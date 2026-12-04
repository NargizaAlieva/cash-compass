import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/stipend/data/datasources/stipend_remote_data_source.dart';
import 'package:cash_compass/features/stipend/data/models/stipend_allowance_model.dart';
import 'package:cash_compass/features/stipend/data/repositories/stipend_repository_impl.dart';
import 'package:cash_compass/features/stipend/domain/usecases/get_stipend_allowance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements StipendRemoteDataSource {}

void main() {
  test('the use case gets the allowance through the repository', () async {
    final remote = MockRemote();
    when(() => remote.getAllowance()).thenAnswer(
      (_) async => StipendAllowanceModel.fromJson({
        'configured': true,
        'stipend_day': 25,
        'next_stipend_date': '2026-12-25',
        'days_left': 21,
        'balance': 40000,
        'reserved_for_payments': 350,
        'daily_allowance': 1888,
        'spent_today': 0,
        'left_today': 1888,
      }),
    );

    final result = await GetStipendAllowance(StipendRepositoryImpl(remote))(
      const NoParams(),
    );

    final allowance = result.getRight().toNullable()!;
    expect(allowance.dailyAllowance, 1888.0);
    expect(allowance.reservedForPayments, 350.0);
    expect(allowance.nextStipendDate, DateTime(2026, 12, 25));
  });

  test('a server error becomes ServerFailure', () async {
    final remote = MockRemote();
    when(
      () => remote.getAllowance(),
    ).thenThrow(const ServerException('Something went wrong', statusCode: 500));

    final result = await StipendRepositoryImpl(remote).getAllowance();

    expect(
      result.getLeft().toNullable(),
      const ServerFailure('Something went wrong'),
    );
  });
}
