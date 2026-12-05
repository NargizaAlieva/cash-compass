import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('hasAtMostTwoDecimals', () {
    test('accepts whole soms and tyiyn', () {
      for (final amount in [
        0.0,
        1.0,
        0.1,
        0.01,
        19.99,
        0.1 + 0.2,
        999999999.99,
      ]) {
        expect(hasAtMostTwoDecimals(amount), isTrue, reason: '$amount');
      }
    });

    test('rejects parts of a tyiyn', () {
      for (final amount in [0.001, 10.555, -2.345]) {
        expect(hasAtMostTwoDecimals(amount), isFalse, reason: '$amount');
      }
    });
  });

  group('checkPositiveAmount', () {
    test('passes a normal amount', () {
      expect(checkPositiveAmount(250.5), isNull);
    });

    test('stops a third digit after the point', () {
      expect(
        checkPositiveAmount(10.555),
        const ValidationFailure('Use at most 2 digits after the point'),
      );
    });

    test('still checks zero and too large amounts first', () {
      expect(
        checkPositiveAmount(0),
        const ValidationFailure('Enter an amount greater than 0'),
      );
      expect(
        checkPositiveAmount(2000000000),
        const ValidationFailure('The amount is too large'),
      );
    });
  });
}
