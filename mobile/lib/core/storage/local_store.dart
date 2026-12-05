import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract final class CacheKeys {
  static const user = 'cache.user';
  static const accounts = 'cache.accounts';
  static const categories = 'cache.categories';
  static const transactions = 'cache.transactions';
  static const pendingTransactions = 'cache.pending_transactions';

  static const all = {
    user,
    accounts,
    categories,
    transactions,
    pendingTransactions,
  };
}

abstract class LocalStore {
  Future<Object?> read(String key);

  Future<void> write(String key, Object? json);

  Future<void> clear();
}

class SharedPrefsLocalStore implements LocalStore {
  SharedPrefsLocalStore([SharedPreferencesAsync? prefs]) : _given = prefs;

  final SharedPreferencesAsync? _given;

  late final SharedPreferencesAsync _prefs = _given ?? SharedPreferencesAsync();

  @override
  Future<Object?> read(String key) async {
    final text = await _prefs.getString(key);
    return text == null ? null : jsonDecode(text);
  }

  @override
  Future<void> write(String key, Object? json) =>
      _prefs.setString(key, jsonEncode(json));

  @override
  Future<void> clear() => _prefs.clear(allowList: CacheKeys.all);
}
