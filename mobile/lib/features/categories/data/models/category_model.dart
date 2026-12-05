import 'package:cash_compass/features/categories/domain/entities/category.dart';

/// A category as the server sends it (JSON). Lives in the data layer and is
/// turned into the domain [Category] with [toEntity].
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.kind,
    required this.icon,
    required this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'] as int,
    name: json['name'] as String,
    kind: json['kind'] as String,
    icon: json['icon'] as String,
    color: json['color'] as String,
  );

  final int id;
  final String name;

  final String kind;
  final String icon;
  final String color;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind,
    'icon': icon,
    'color': color,
  };

  Category toEntity() => Category(
    id: id,
    name: name,
    kind: CategoryKind.values.byName(kind),
    icon: icon,
    color: color,
  );
}
