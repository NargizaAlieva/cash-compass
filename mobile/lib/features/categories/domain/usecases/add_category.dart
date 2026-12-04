import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:cash_compass/features/categories/domain/usecases/category_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class AddCategoryParams extends Equatable {
  const AddCategoryParams({
    required this.name,
    required this.kind,
    required this.icon,
    required this.color,
  });

  final String name;
  final CategoryKind kind;
  final String icon;
  final String color;

  @override
  List<Object?> get props => [name, kind, icon, color];
}

class AddCategory extends UseCase<Unit, AddCategoryParams> {
  const AddCategory(this._repository);

  final CategoriesRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(AddCategoryParams params) async {
    final invalid =
        checkCategoryName(params.name) ?? checkCategoryColor(params.color);
    if (invalid != null) {
      return Left(invalid);
    }
    return _repository.addCategory(
      name: params.name.trim(),
      kind: params.kind,
      icon: params.icon,
      color: params.color,
    );
  }
}
