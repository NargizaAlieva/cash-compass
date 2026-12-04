import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/categories/domain/repositories/categories_repository.dart';
import 'package:cash_compass/features/categories/domain/usecases/add_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/get_categories.dart';
import 'package:cash_compass/features/categories/domain/usecases/update_category.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockCategoriesRepository extends Mock implements CategoriesRepository {}

const food = Category(
  id: 1,
  name: 'Food',
  kind: CategoryKind.expense,
  icon: 'restaurant',
  color: '#EF6C00',
);

void main() {
  late MockCategoriesRepository repository;

  setUpAll(() => registerFallbackValue(CategoryKind.expense));
  setUp(() => repository = MockCategoriesRepository());

  void addReturns(Either<Failure, Unit> result) => when(
    () => repository.addCategory(
      name: any(named: 'name'),
      kind: any(named: 'kind'),
      icon: any(named: 'icon'),
      color: any(named: 'color'),
    ),
  ).thenAnswer((_) async => result);

  group('GetCategories', () {
    test('returns what the repository returns', () async {
      when(() => repository.getCategories())
          .thenAnswer((_) async => const Right([food]));

      final result = await GetCategories(repository)(const NoParams());

      expect(result, const Right<Failure, List<Category>>([food]));
    });
  });

  group('AddCategory', () {
    test('trims the name and saves the category', () async {
      addReturns(const Right(unit));

      final result = await AddCategory(repository)(
        const AddCategoryParams(
          name: '  Coffee  ',
          kind: CategoryKind.expense,
          icon: 'local_cafe',
          color: '#6D4C41',
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => repository.addCategory(
          name: 'Coffee',
          kind: CategoryKind.expense,
          icon: 'local_cafe',
          color: '#6D4C41',
        ),
      ).called(1);
    });

    test('an empty name is refused before the request', () async {
      final result = await AddCategory(repository)(
        const AddCategoryParams(
          name: '   ',
          kind: CategoryKind.expense,
          icon: 'category',
          color: '#607D8B',
        ),
      );

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure('Enter a name')),
      );
      verifyNever(
        () => repository.addCategory(
          name: any(named: 'name'),
          kind: any(named: 'kind'),
          icon: any(named: 'icon'),
          color: any(named: 'color'),
        ),
      );
    });

    test('a name longer than 50 characters is refused', () async {
      final result = await AddCategory(repository)(
        AddCategoryParams(
          name: 'x' * 51,
          kind: CategoryKind.expense,
          icon: 'category',
          color: '#607D8B',
        ),
      );

      expect(result.getLeft().toNullable(), isA<ValidationFailure>());
    });

    test('a color that is not #RRGGBB is refused', () async {
      final result = await AddCategory(repository)(
        const AddCategoryParams(
          name: 'Coffee',
          kind: CategoryKind.expense,
          icon: 'category',
          color: 'brown',
        ),
      );

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure('Pick a color')),
      );
    });

    test('a server failure is passed on', () async {
      addReturns(
        const Left(ServerFailure('Category with this name already exists')),
      );

      final result = await AddCategory(repository)(
        const AddCategoryParams(
          name: 'Food',
          kind: CategoryKind.expense,
          icon: 'restaurant',
          color: '#EF6C00',
        ),
      );

      expect(
        result,
        const Left<Failure, Unit>(
          ServerFailure('Category with this name already exists'),
        ),
      );
    });
  });

  group('UpdateCategory', () {
    test('checks the name the same way as AddCategory', () async {
      final result = await UpdateCategory(repository)(
        const UpdateCategoryParams(
          id: 1,
          name: '',
          icon: 'restaurant',
          color: '#EF6C00',
        ),
      );

      expect(
        result,
        const Left<Failure, Unit>(ValidationFailure('Enter a name')),
      );
    });

    test('saves a valid change', () async {
      when(
        () => repository.updateCategory(
          id: 1,
          name: 'Eating out',
          icon: 'restaurant',
          color: '#EF6C00',
        ),
      ).thenAnswer((_) async => const Right(unit));

      final result = await UpdateCategory(repository)(
        const UpdateCategoryParams(
          id: 1,
          name: 'Eating out ',
          icon: 'restaurant',
          color: '#EF6C00',
        ),
      );

      expect(result, const Right<Failure, Unit>(unit));
    });
  });

  group('DeleteCategory', () {
    test('deletes by id', () async {
      when(() => repository.deleteCategory(1))
          .thenAnswer((_) async => const Right(unit));

      final result = await DeleteCategory(repository)(1);

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.deleteCategory(1)).called(1);
    });
  });
}
