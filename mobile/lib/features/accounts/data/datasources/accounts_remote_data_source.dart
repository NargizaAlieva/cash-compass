import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/accounts/data/models/account_model.dart';

abstract class AccountsRemoteDataSource {
  Future<AccountsSummaryModel> getAccounts();

  Future<void> addAccount(Map<String, dynamic> body);

  Future<void> updateAccount(int id, Map<String, dynamic> body);

  Future<void> deleteAccount(int id);
}

class AccountsRemoteDataSourceImpl implements AccountsRemoteDataSource {
  const AccountsRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<AccountsSummaryModel> getAccounts() async =>
      AccountsSummaryModel.fromJson(
        await _api.get('/accounts') as Map<String, dynamic>,
      );

  @override
  Future<void> addAccount(Map<String, dynamic> body) =>
      _api.post('/accounts', data: body);

  @override
  Future<void> updateAccount(int id, Map<String, dynamic> body) =>
      _api.put('/accounts/$id', data: body);

  @override
  Future<void> deleteAccount(int id) => _api.delete('/accounts/$id');
}
