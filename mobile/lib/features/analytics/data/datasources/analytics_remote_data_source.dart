import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/analytics/data/models/month_analytics_model.dart';
import 'package:intl/intl.dart';

abstract class AnalyticsRemoteDataSource {
  Future<MonthAnalyticsModel> getMonth(DateTime month);
}

class AnalyticsRemoteDataSourceImpl implements AnalyticsRemoteDataSource {
  const AnalyticsRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<MonthAnalyticsModel> getMonth(DateTime month) async {
    final data = await _api.get(
      '/analytics/month',
      query: {'month': DateFormat('yyyy-MM').format(month)},
    );
    return MonthAnalyticsModel.fromJson(data as Map<String, dynamic>);
  }
}
