import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/goals/data/models/goal_model.dart';

/// The /goals endpoints. Throws ApiException on an error.
abstract class GoalsRemoteDataSource {
  Future<GoalsOverviewModel> getGoals();

  Future<void> addGoal(Map<String, dynamic> body);

  Future<void> updateGoal(int id, Map<String, dynamic> body);

  Future<void> deleteGoal(int id);
}

class GoalsRemoteDataSourceImpl implements GoalsRemoteDataSource {
  const GoalsRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<GoalsOverviewModel> getGoals() async => GoalsOverviewModel.fromJson(
    await _api.get('/goals') as Map<String, dynamic>,
  );

  @override
  Future<void> addGoal(Map<String, dynamic> body) =>
      _api.post('/goals', data: body);

  @override
  Future<void> updateGoal(int id, Map<String, dynamic> body) =>
      _api.put('/goals/$id', data: body);

  @override
  Future<void> deleteGoal(int id) => _api.delete('/goals/$id');
}
