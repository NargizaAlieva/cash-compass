import 'package:cash_compass/core/error/failures.dart';

const minPasswordLength = 6;
const maxPasswordLength = 64;
const maxUserNameLength = 100;

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

ValidationFailure? checkEmail(String email) => _email.hasMatch(email.trim())
    ? null
    : const ValidationFailure('Enter a valid email');

ValidationFailure? checkNewPassword(String password) {
  if (password.length < minPasswordLength) {
    return const ValidationFailure(
      'The password needs at least $minPasswordLength characters',
    );
  }
  if (password.length > maxPasswordLength) {
    return const ValidationFailure(
      'The password can be at most $maxPasswordLength characters',
    );
  }
  return null;
}

ValidationFailure? checkUserName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return const ValidationFailure('Enter your name');
  }
  if (trimmed.length > maxUserNameLength) {
    return const ValidationFailure('The name is too long');
  }
  return null;
}
