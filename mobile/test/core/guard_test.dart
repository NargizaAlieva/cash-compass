import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a successful call becomes Right with its value', () async {
    final result = await guardApiCall(() async => 42);

    expect(result.getRight().toNullable(), 42);
  });

  test('an ApiException becomes Left with the matching failure', () async {
    final result = await guardApiCall<int>(
      () async => throw const NetworkException('No connection to the server'),
    );

    expect(
      result.getLeft().toNullable(),
      const NetworkFailure('No connection to the server'),
    );
  });

  test('other errors are bugs and are not hidden', () {
    expect(
      guardApiCall<int>(() async => throw StateError('bug')),
      throwsStateError,
    );
  });
}
