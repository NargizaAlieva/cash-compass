import 'package:cash_compass/core/storage/local_store.dart';
import 'package:cash_compass/features/categories/data/models/category_model.dart';

abstract class CategoriesLocalDataSource {
  Future<void> save(List<CategoryModel> categories);

  Future<List<CategoryModel>?> read();
}

class CategoriesLocalDataSourceImpl implements CategoriesLocalDataSource {
  const CategoriesLocalDataSourceImpl(this._store);

  final LocalStore _store;

  @override
  Future<void> save(List<CategoryModel> categories) => _store.write(
    CacheKeys.categories,
    [for (final category in categories) category.toJson()],
  );

  @override
  Future<List<CategoryModel>?> read() async {
    final json = await _store.read(CacheKeys.categories) as List<dynamic>?;
    return json
        ?.map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
