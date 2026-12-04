import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/analytics/domain/entities/month_analytics.dart';
import 'package:fpdart/fpdart.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, MonthAnalytics>> getMonth(DateTime month);
}
