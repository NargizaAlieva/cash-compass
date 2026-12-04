import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:cash_compass/features/analytics/domain/usecases/get_month_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}

void main() {
  test('any day of the month asks for the first day', () async {
    final repository = MockAnalyticsRepository();
    when(() => repository.getMonth(DateTime(2026, 12))).thenAnswer(
      (_) async => const Left(NetworkFailure('No connection to the server')),
    );

    final result = await GetMonthAnalytics(repository)(
      DateTime(2026, 12, 4, 15),
    );

    expect(result.getLeft().toNullable(), isA<NetworkFailure>());
    verify(() => repository.getMonth(DateTime(2026, 12))).called(1);
  });
}
