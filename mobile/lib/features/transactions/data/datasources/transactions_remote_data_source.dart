import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/transactions/data/models/transaction_model.dart';

abstract class TransactionsRemoteDataSource {
  Future<List<TransactionModel>> getTransactions({required int limit});

  Future<void> addTransaction(TransactionDraftModel draft);

  Future<void> updateTransaction(int id, TransactionDraftModel draft);

  Future<void> deleteTransaction(int id);
}

class TransactionsRemoteDataSourceImpl implements TransactionsRemoteDataSource {
  const TransactionsRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<TransactionModel>> getTransactions({required int limit}) async {
    final data = await _api.get(
      '/transactions',
      query: {'limit': limit},
    ) as List<dynamic>;
    return data
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addTransaction(TransactionDraftModel draft) =>
      _api.post('/transactions', data: draft.toJson());

  @override
  Future<void> updateTransaction(int id, TransactionDraftModel draft) =>
      _api.put('/transactions/$id', data: draft.toJson());

  @override
  Future<void> deleteTransaction(int id) => _api.delete('/transactions/$id');
}
