import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final importPattern = RegExp(
    r'''^import\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );

  List<String> violations(
    String layer,
    bool Function(String import) isForbidden,
  ) {
    final found = <String>[];
    final features = Directory('lib/features');
    for (final entity in features.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll(r'\', '/');
      if (!path.contains('/$layer/')) continue;
      for (final match in importPattern.allMatches(entity.readAsStringSync())) {
        final import = match.group(1)!;
        if (isForbidden(import)) found.add('$path -> $import');
      }
    }
    return found;
  }

  test('domain imports only core, equatable and fpdart', () {
    final result = violations('domain', (import) {
      if (import.startsWith('dart:')) return false;
      if (import.startsWith('package:equatable/')) return false;
      if (import.startsWith('package:fpdart/')) return false;
      if (import.startsWith('package:cash_compass/core/')) {
        return import.contains('/network/') || import.contains('/storage/');
      }
      if (import.startsWith('package:cash_compass/features/')) {
        return !import.contains('/domain/');
      }
      return import.startsWith('package:') ||
          import.contains('/data/') ||
          import.contains('/presentation/');
    });
    expect(result, isEmpty, reason: result.join('\n'));
  });

  test('presentation does not import data', () {
    final result = violations(
      'presentation',
      (import) =>
          import.contains('/data/') ||
          import.startsWith('package:dio/') ||
          import.contains('/core/network/') ||
          import.contains('/core/storage/'),
    );
    expect(result, isEmpty, reason: result.join('\n'));
  });

  test('data does not import presentation', () {
    final result = violations(
      'data',
      (import) =>
          import.contains('/presentation/') ||
          import.startsWith('package:flutter/') ||
          import.startsWith('package:flutter_bloc/'),
    );
    expect(result, isEmpty, reason: result.join('\n'));
  });
}
