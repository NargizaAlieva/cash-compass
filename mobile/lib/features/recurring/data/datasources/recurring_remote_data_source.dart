import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/recurring/data/models/recurring_payment_model.dart';

abstract class RecurringRemoteDataSource {
  Future<RecurringSummaryModel> getPayments();

  Future<void> addPayment(Map<String, dynamic> body);

  Future<void> updatePayment(int id, Map<String, dynamic> body);

  Future<void> deletePayment(int id);
}

class RecurringRemoteDataSourceImpl implements RecurringRemoteDataSource {
  const RecurringRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<RecurringSummaryModel> getPayments() async =>
      RecurringSummaryModel.fromJson(
        await _api.get('/recurring') as Map<String, dynamic>,
      );

  @override
  Future<void> addPayment(Map<String, dynamic> body) =>
      _api.post('/recurring', data: body);

  @override
  Future<void> updatePayment(int id, Map<String, dynamic> body) =>
      _api.put('/recurring/$id', data: body);

  @override
  Future<void> deletePayment(int id) => _api.delete('/recurring/$id');
}
