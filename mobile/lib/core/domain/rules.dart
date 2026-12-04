import 'package:cash_compass/core/error/failures.dart';

const maxAmount = 1000000000;

const maxNameLength = 50;

ValidationFailure? checkName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return const ValidationFailure('Enter a name');
  }
  if (trimmed.length > maxNameLength) {
    return const ValidationFailure(
      'The name can be at most $maxNameLength characters',
    );
  }
  return null;
}

ValidationFailure? checkPositiveAmount(
  double amount, {
  String message = 'Enter an amount greater than 0',
}) {
  if (amount <= 0) {
    return ValidationFailure(message);
  }
  if (amount > maxAmount) {
    return const ValidationFailure('The amount is too large');
  }
  return null;
}
