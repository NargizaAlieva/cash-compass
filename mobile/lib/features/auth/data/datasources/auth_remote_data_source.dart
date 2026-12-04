import 'package:cash_compass/core/network/api_client.dart';

abstract class AuthRemoteDataSource {
  Future<String> login({required String email, required String password});

  Future<String> register({
    required String name,
    required String email,
    required String password,
  });

  Future<Map<String, dynamic>> getMe();

  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> body);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return data['access_token'] as String;
  }

  @override
  Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
    return data['access_token'] as String;
  }

  @override
  Future<Map<String, dynamic>> getMe() async =>
      await _api.get('/auth/me') as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> updateMe(Map<String, dynamic> body) async =>
      await _api.put('/auth/me', data: body) as Map<String, dynamic>;
}
