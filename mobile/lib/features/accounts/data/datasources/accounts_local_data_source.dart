import 'package:cash_compass/core/storage/local_store.dart';
import 'package:cash_compass/features/accounts/data/models/account_model.dart';

abstract class AccountsLocalDataSource {
  Future<void> save(AccountsSummaryModel summary);

  Future<AccountsSummaryModel?> read();
}

class AccountsLocalDataSourceImpl implements AccountsLocalDataSource {
  const AccountsLocalDataSourceImpl(this._store);

  final LocalStore _store;

  @override
  Future<void> save(AccountsSummaryModel summary) =>
      _store.write(CacheKeys.accounts, summary.json);

  @override
  Future<AccountsSummaryModel?> read() async {
    final json = await _store.read(CacheKeys.accounts) as Map<String, dynamic>?;
    return json == null ? null : AccountsSummaryModel(json);
  }
}
