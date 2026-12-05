import 'dart:convert';

import 'package:cash_compass/core/storage/local_store.dart';

/// [LocalStore] in memory. Goes through JSON text like the real one,
/// so a test catches what cannot be saved.
class MemoryStore implements LocalStore {
  final values = <String, String>{};

  @override
  Future<Object?> read(String key) async {
    final text = values[key];
    return text == null ? null : jsonDecode(text);
  }

  @override
  Future<void> write(String key, Object? json) async =>
      values[key] = jsonEncode(json);

  @override
  Future<void> clear() async => values.clear();
}
