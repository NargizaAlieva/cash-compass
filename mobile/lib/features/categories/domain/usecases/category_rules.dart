import 'package:cash_compass/core/error/failures.dart';

const maxCategoryNameLength = 50;

ValidationFailure? checkCategoryName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return const ValidationFailure('Enter a name');
  }
  if (trimmed.length > maxCategoryNameLength) {
    return const ValidationFailure(
      'The name can be at most $maxCategoryNameLength characters',
    );
  }
  return null;
}

final _hexColor = RegExp(r'^#[0-9A-Fa-f]{6}$');

ValidationFailure? checkCategoryColor(String color) =>
    _hexColor.hasMatch(color) ? null : const ValidationFailure('Pick a color');
