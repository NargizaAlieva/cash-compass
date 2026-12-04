import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/budgets/data/budget.dart';

class BudgetsRepository {
  BudgetsRepository(this._api);

  final ApiClient _api;

  Future<BudgetsOverview> fetchOverview() async {
    final data = await _api.get('/budgets');
    return BudgetsOverview.fromJson(data as Map<String, dynamic>);
  }

  Future<void> setLimit(int categoryId, double amount) =>
      _api.put('/budgets/$categoryId', data: {'limit_amount': amount});

  Future<void> removeLimit(int categoryId) =>
      _api.delete('/budgets/$categoryId');
}