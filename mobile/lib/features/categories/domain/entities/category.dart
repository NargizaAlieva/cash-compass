import 'package:equatable/equatable.dart';

enum CategoryKind { expense, income }

/// A category of transactions, e.g. "Food" or "Stipend".
/// Plain Dart: it knows nothing about JSON or the server.
class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    required this.color,
  });

  final int id;
  final String name;
  final CategoryKind kind;

  final String icon;

  final String color;

  @override
  List<Object?> get props => [id, name, kind, icon, color];
}
