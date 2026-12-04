import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/analytics/data/datasources/analytics_remote_data_source.dart';
import 'package:cash_compass/features/analytics/data/repositories/analytics_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements AnalyticsRemoteDataSource {}

void main() {
  test('an expired token becomes UnauthorizedFailure', () async {
    final remote = MockRemote();
    when(() => remote.getMonth(DateTime(2026, 12)))
        .thenThrow(const UnauthorizedException());

    final result = await AnalyticsRepositoryImpl(remote)
        .getMonth(DateTime(2026, 12));

    expect(result.getLeft().toNullable(), isA<UnauthorizedFailure>());
  });
}
