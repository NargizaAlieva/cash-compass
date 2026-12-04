import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/stipend/data/models/stipend_allowance_model.dart';

abstract class StipendRemoteDataSource {
  Future<StipendAllowanceModel> getAllowance();
}

class StipendRemoteDataSourceImpl implements StipendRemoteDataSource {
  const StipendRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<StipendAllowanceModel> getAllowance() async =>
      StipendAllowanceModel.fromJson(
        await _api.get('/stipend/allowance') as Map<String, dynamic>,
      );
}
