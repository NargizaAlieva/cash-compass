import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/budgets/data/models/budget_model.dart';

abstract class BudgetsRemoteDataSource {
  Future<BudgetsOverviewModel> getBudgets();

  Future<void> setLimit(int categoryId, double amount);

  Future<void> removeLimit(int categoryId);
}

class BudgetsRemoteDataSourceImpl implements BudgetsRemoteDataSource {
  const BudgetsRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<BudgetsOverviewModel> getBudgets() async =>
      BudgetsOverviewModel.fromJson(
        await _api.get('/budgets') as Map<String, dynamic>,
      );

  @override
  Future<void> setLimit(int categoryId, double amount) =>
      _api.put('/budgets/$categoryId', data: {'limit_amount': amount});

  @override
  Future<void> removeLimit(int categoryId) =>
      _api.delete('/budgets/$categoryId');
}
