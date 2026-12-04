import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetCategories extends UseCase<List<Category>, NoParams> {
  const GetCategories(this._repository);

  final CategoriesRepository _repository;

  @override
  Future<Either<Failure, List<Category>>> call(NoParams params) =>
      _repository.getCategories();
}
