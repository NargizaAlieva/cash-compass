import 'package:cash_compass/core/storage/token_storage.dart';

abstract class AuthLocalDataSource {
  Future<String?> readToken();

  Future<void> saveToken(String token);

  Future<void> deleteToken();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  const AuthLocalDataSourceImpl(this._storage);

  final TokenStorage _storage;

  @override
  Future<String?> readToken() => _storage.read();

  @override
  Future<void> saveToken(String token) => _storage.save(token);

  @override
  Future<void> deleteToken() => _storage.delete();
}
