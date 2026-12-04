import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:fpdart/fpdart.dart';

/// What the domain needs from the place where categories are stored.
///
/// The domain declares this interface, and the data layer implements it
/// (CategoriesRepositoryImpl), so the domain never depends on the data layer.
abstract class CategoriesRepository {
  Future<Either<Failure, List<Category>>> getCategories();

  Future<Either<Failure, Unit>> addCategory({
    required String name,
    required CategoryKind kind,
    required String icon,
    required String color,
  });

  Future<Either<Failure, Unit>> updateCategory({
    required int id,
    required String name,
    required String icon,
    required String color,
  });

  Future<Either<Failure, Unit>> deleteCategory(int id);
}
