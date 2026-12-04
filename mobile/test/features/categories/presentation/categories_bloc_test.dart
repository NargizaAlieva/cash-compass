import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/categories/domain/usecases/add_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/get_categories.dart';
import 'package:cash_compass/features/categories/domain/usecases/update_category.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCategories extends Mock implements GetCategories {}

class MockAddCategory extends Mock implements AddCategory {}

class MockUpdateCategory extends Mock implements UpdateCategory {}

class MockDeleteCategory extends Mock implements DeleteCategory {}

const food = Category(
  id: 1,
  name: 'Food',
  kind: CategoryKind.expense,
  icon: 'restaurant',
  color: '#EF6C00',
);
const stipend = Category(
  id: 2,
  name: 'Stipend',
  kind: CategoryKind.income,
  icon: 'school',
  color: '#2E7D32',
);

void main() {
  late MockGetCategories getCategories;
  late MockAddCategory addCategory;
  late MockUpdateCategory updateCategory;
  late MockDeleteCategory deleteCategory;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(
      const AddCategoryParams(
        name: '',
        kind: CategoryKind.expense,
        icon: '',
        color: '',
      ),
    );
  });

  setUp(() {
    getCategories = MockGetCategories();
    addCategory = MockAddCategory();
    updateCategory = MockUpdateCategory();
    deleteCategory = MockDeleteCategory();
  });

  CategoriesBloc buildBloc() => CategoriesBloc(
    getCategories: getCategories,
    addCategory: addCategory,
    updateCategory: updateCategory,
    deleteCategory: deleteCategory,
  );

  test('byKind splits expenses and income', () {
    const state = CategoriesState(categories: [food, stipend]);
    expect(state.byKind(CategoryKind.expense), [food]);
    expect(state.byKind(CategoryKind.income), [stipend]);
  });

  blocTest<CategoriesBloc, CategoriesState>(
    'CategoriesRequested loads categories',
    build: () {
      when(() => getCategories(any()))
          .thenAnswer((_) async => const Right([food, stipend]));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const CategoriesRequested()),
    expect: () => [
      const CategoriesState(status: CategoriesStatus.loading),
      const CategoriesState(
        status: CategoriesStatus.success,
        categories: [food, stipend],
      ),
    ],
  );

  blocTest<CategoriesBloc, CategoriesState>(
    'CategoriesRequested shows a failure',
    build: () {
      when(() => getCategories(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('No connection to the server')),
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(const CategoriesRequested()),
    expect: () => [
      const CategoriesState(status: CategoriesStatus.loading),
      const CategoriesState(
        status: CategoriesStatus.failure,
        errorMessage: 'No connection to the server',
      ),
    ],
  );

  blocTest<CategoriesBloc, CategoriesState>(
    'CategoryAdded shows the failure and keeps the list',
    build: () {
      when(() => addCategory(any())).thenAnswer(
        (_) async =>
            const Left(ServerFailure('Category with this name already exists')),
      );
      return buildBloc();
    },
    seed: () => const CategoriesState(
      status: CategoriesStatus.success,
      categories: [food],
    ),
    act: (bloc) => bloc.add(
      const CategoryAdded(
        name: 'Food',
        kind: CategoryKind.expense,
        icon: 'restaurant',
        color: '#EF6C00',
      ),
    ),
    expect: () => [
      const CategoriesState(
        status: CategoriesStatus.success,
        categories: [food],
        errorMessage: 'Category with this name already exists',
      ),
    ],
    verify: (_) => verifyNever(() => getCategories(any())),
  );

  blocTest<CategoriesBloc, CategoriesState>(
    'CategoryDeleted deletes and reloads',
    build: () {
      when(() => deleteCategory(1)).thenAnswer((_) async => const Right(unit));
      when(() => getCategories(any()))
          .thenAnswer((_) async => const Right([stipend]));
      return buildBloc();
    },
    seed: () => const CategoriesState(
      status: CategoriesStatus.success,
      categories: [food, stipend],
    ),
    act: (bloc) => bloc.add(const CategoryDeleted(1)),
    expect: () => [
      const CategoriesState(
        status: CategoriesStatus.success,
        categories: [stipend],
      ),
    ],
    verify: (_) => verify(() => deleteCategory(1)).called(1),
  );
}
