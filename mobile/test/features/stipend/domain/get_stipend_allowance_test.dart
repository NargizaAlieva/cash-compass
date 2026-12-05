import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/stipend/domain/repositories/stipend_repository.dart';
import 'package:cash_compass/features/stipend/domain/usecases/get_stipend_allowance.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockStipendRepository extends Mock implements StipendRepository {}

void main() {
  test('passes the failure of the repository through unchanged', () async {
    final repository = MockStipendRepository();
    when(() => repository.getAllowance()).thenAnswer(
      (_) async => const Left(UnauthorizedFailure('Please log in again')),
    );

    final result = await GetStipendAllowance(repository)(const NoParams());

    expect(
      result.getLeft().toNullable(),
      const UnauthorizedFailure('Please log in again'),
    );
    verify(() => repository.getAllowance()).called(1);
  });
}
