import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteCategory extends UseCase<Unit, int> {
  const DeleteCategory(this._repository);

  final CategoriesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int id) => _repository.deleteCategory(id);
}
