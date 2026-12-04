import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/network/api_client.dart';
import 'package:cash_compass/features/categories/data/models/category_model.dart';

/// Talks to the /categories endpoints of the server.
///
/// On an error it throws an [ApiException] (ServerException,
/// NetworkException, UnauthorizedException); the repository turns it into
/// a Failure.
abstract class CategoriesRemoteDataSource {
  Future<List<CategoryModel>> getCategories();

  Future<void> addCategory({
    required String name,
    required String kind,
    required String icon,
    required String color,
  });

  Future<void> updateCategory({
    required int id,
    required String name,
    required String icon,
    required String color,
  });

  Future<void> deleteCategory(int id);
}

class CategoriesRemoteDataSourceImpl implements CategoriesRemoteDataSource {
  const CategoriesRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<CategoryModel>> getCategories() async {
    final data = await _api.get('/categories') as List<dynamic>;
    return data
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> addCategory({
    required String name,
    required String kind,
    required String icon,
    required String color,
  }) => _api.post(
    '/categories',
    data: {'name': name, 'kind': kind, 'icon': icon, 'color': color},
  );

  @override
  Future<void> updateCategory({
    required int id,
    required String name,
    required String icon,
    required String color,
  }) => _api.put(
    '/categories/$id',
    data: {'name': name, 'icon': icon, 'color': color},
  );

  @override
  Future<void> deleteCategory(int id) => _api.delete('/categories/$id');
}
