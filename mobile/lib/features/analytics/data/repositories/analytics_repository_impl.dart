import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/analytics/data/datasources/analytics_remote_data_source.dart';
import 'package:cash_compass/features/analytics/domain/entities/month_analytics.dart';
import 'package:cash_compass/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:fpdart/fpdart.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  const AnalyticsRepositoryImpl(this._remote);

  final AnalyticsRemoteDataSource _remote;

  @override
  Future<Either<Failure, MonthAnalytics>> getMonth(DateTime month) =>
      guardApiCall(() async => (await _remote.getMonth(month)).toEntity());
}
