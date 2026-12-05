import 'package:cash_compass/core/storage/local_store.dart';
import 'package:cash_compass/core/storage/token_storage.dart';

abstract class AuthLocalDataSource {
  Future<String?> readToken();

  Future<void> saveToken(String token);

  Future<void> deleteToken();

  Future<void> saveUser(Map<String, dynamic> json);

  Future<Map<String, dynamic>?> readUser();

  Future<void> clearCache();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage, this._store);

  final TokenStorage _storage;
  final LocalStore _store;

  @override
  Future<String?> readToken() => _storage.read();

  @override
  Future<void> saveToken(String token) => _storage.save(token);

  @override
  Future<void> deleteToken() => _storage.delete();

  @override
  Future<void> saveUser(Map<String, dynamic> json) =>
      _store.write(CacheKeys.user, json);

  @override
  Future<Map<String, dynamic>?> readUser() async =>
      await _store.read(CacheKeys.user) as Map<String, dynamic>?;

  @override
  Future<void> clearCache() => _store.clear();
}
