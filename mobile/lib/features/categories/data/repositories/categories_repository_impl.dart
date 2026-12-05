import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_local_data_source.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_remote_data_source.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The data layer's side of [CategoriesRepository]: calls the server through
/// the data source, turns models into entities and exceptions into failures.
class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl(this._remote, this._local);

  final CategoriesRemoteDataSource _remote;
  final CategoriesLocalDataSource _local;

  @override
  Future<Either<Failure, List<Category>>> getCategories() =>
      guardApiCall(() async {
        final models = await withOfflineFallback(() async {
          final fresh = await _remote.getCategories();
          await _local.save(fresh);
          return fresh;
        }, _local.read);
        return models.map((model) => model.toEntity()).toList();
      });

  @override
  Future<Either<Failure, Unit>> addCategory({
    required String name,
    required CategoryKind kind,
    required String icon,
    required String color,
  }) => guardApiCall(() async {
    await _remote.addCategory(
      name: name,
      kind: kind.name,
      icon: icon,
      color: color,
    );
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> updateCategory({
    required int id,
    required String name,
    required String icon,
    required String color,
  }) => guardApiCall(() async {
    await _remote.updateCategory(id: id, name: name, icon: icon, color: color);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> deleteCategory(int id) =>
      guardApiCall(() async {
        await _remote.deleteCategory(id);
        return unit;
      });
}
