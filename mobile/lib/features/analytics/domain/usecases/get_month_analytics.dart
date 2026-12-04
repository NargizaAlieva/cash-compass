import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/analytics/domain/entities/month_analytics.dart';
import 'package:cash_compass/features/analytics/domain/repositories/analytics_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetMonthAnalytics extends UseCase<MonthAnalytics, DateTime> {
  const GetMonthAnalytics(this._repository);

  final AnalyticsRepository _repository;

  @override
  Future<Either<Failure, MonthAnalytics>> call(DateTime month) =>
      _repository.getMonth(DateTime(month.year, month.month));
}
