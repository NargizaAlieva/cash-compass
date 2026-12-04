import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/analytics/data/month_analytics.dart';
import 'package:intl/intl.dart';

class AnalyticsRepository {
  AnalyticsRepository(this._api);

  final ApiClient _api;

  Future<MonthAnalytics> fetchMonth(DateTime month) async {
    final data = await _api.get(
      '/analytics/month',
      query: {'month': DateFormat('yyyy-MM').format(month)},
    );
    return MonthAnalytics.fromJson(data as Map<String, dynamic>);
  }
}