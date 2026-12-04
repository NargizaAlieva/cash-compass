import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:cash_compass/features/categories/domain/usecases/category_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class UpdateCategoryParams extends Equatable {
  const UpdateCategoryParams({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final int id;
  final String name;
  final String icon;
  final String color;

  @override
  List<Object?> get props => [id, name, icon, color];
}

class UpdateCategory extends UseCase<Unit, UpdateCategoryParams> {
  const UpdateCategory(this._repository);

  final CategoriesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateCategoryParams params) async {
    final invalid =
        checkCategoryName(params.name) ?? checkCategoryColor(params.color);
    if (invalid != null) {
      return Left(invalid);
    }
    return _repository.updateCategory(
      id: params.id,
      name: params.name.trim(),
      icon: params.icon,
      color: params.color,
    );
  }
}
