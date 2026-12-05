import 'package:cash_compass/core/storage/local_store.dart';
import 'package:cash_compass/features/transactions/data/models/transaction_model.dart';

abstract class TransactionsLocalDataSource {
  Future<void> saveTransactions(List<TransactionModel> transactions);

  Future<List<TransactionModel>?> readTransactions();

  Future<List<PendingTransactionModel>> readPending();

  Future<void> savePending(List<PendingTransactionModel> pending);
}

class TransactionsLocalDataSourceImpl implements TransactionsLocalDataSource {
  const TransactionsLocalDataSourceImpl(this._store);

  final LocalStore _store;

  @override
  Future<void> saveTransactions(List<TransactionModel> transactions) =>
      _store.write(CacheKeys.transactions, [
        for (final transaction in transactions) transaction.json,
      ]);

  @override
  Future<List<TransactionModel>?> readTransactions() async {
    final json = await _store.read(CacheKeys.transactions) as List<dynamic>?;
    return json
        ?.map((item) => TransactionModel(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<PendingTransactionModel>> readPending() async {
    final json =
        await _store.read(CacheKeys.pendingTransactions) as List<dynamic>?;
    return [
      for (final item in json ?? const [])
        PendingTransactionModel.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> savePending(List<PendingTransactionModel> pending) =>
      _store.write(CacheKeys.pendingTransactions, [
        for (final item in pending) item.toJson(),
      ]);
}
