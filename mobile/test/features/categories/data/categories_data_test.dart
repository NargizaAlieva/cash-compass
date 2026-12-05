import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_local_data_source.dart';
import 'package:cash_compass/features/categories/data/datasources/categories_remote_data_source.dart';
import 'package:cash_compass/features/categories/data/models/category_model.dart';
import 'package:cash_compass/features/categories/data/repositories/categories_repository_impl.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/memory_store.dart';

class MockRemoteDataSource extends Mock implements CategoriesRemoteDataSource {}

const foodJson = {
  'id': 1,
  'name': 'Food',
  'kind': 'expense',
  'icon': 'restaurant',
  'color': '#EF6C00',
};

const food = Category(
  id: 1,
  name: 'Food',
  kind: CategoryKind.expense,
  icon: 'restaurant',
  color: '#EF6C00',
);

void main() {
  group('CategoryModel', () {
    test('reads the server JSON and becomes the domain entity', () {
      expect(CategoryModel.fromJson(foodJson).toEntity(), food);
    });

    test('reads an income category', () {
      final model = CategoryModel.fromJson({...foodJson, 'kind': 'income'});
      expect(model.toEntity().kind, CategoryKind.income);
    });
  });

  group('CategoriesRepositoryImpl', () {
    late MockRemoteDataSource remote;
    late CategoriesRepositoryImpl repository;

    setUp(() {
      remote = MockRemoteDataSource();
      repository = CategoriesRepositoryImpl(
        remote,
        CategoriesLocalDataSourceImpl(MemoryStore()),
      );
    });

    test('offline the categories from the last time are shown', () async {
      when(() => remote.getCategories())
          .thenAnswer((_) async => [CategoryModel.fromJson(foodJson)]);
      await repository.getCategories();
      when(() => remote.getCategories()).thenThrow(const NetworkException());

      final result = await repository.getCategories();

      expect(result.getRight().toNullable(), [food]);
    });

    test('returns entities on success', () async {
      when(() => remote.getCategories())
          .thenAnswer((_) async => [CategoryModel.fromJson(foodJson)]);

      final result = await repository.getCategories();

      expect(result.getRight().toNullable(), [food]);
    });

    test('sends the kind as the API word', () async {
      when(
        () => remote.addCategory(
          name: 'Food',
          kind: 'expense',
          icon: 'restaurant',
          color: '#EF6C00',
        ),
      ).thenAnswer((_) async {});

      final result = await repository.addCategory(
        name: 'Food',
        kind: CategoryKind.expense,
        icon: 'restaurant',
        color: '#EF6C00',
      );

      expect(result, const Right<Failure, Unit>(unit));
    });

    test('a server error becomes ServerFailure with its text', () async {
      when(
        () => remote.deleteCategory(1),
      ).thenThrow(const ServerException('Category not found', statusCode: 404));

      final result = await repository.deleteCategory(1);

      expect(
        result,
        const Left<Failure, Unit>(ServerFailure('Category not found')),
      );
    });

    test('no connection becomes NetworkFailure', () async {
      when(() => remote.getCategories()).thenThrow(const NetworkException());

      final result = await repository.getCategories();

      expect(
        result,
        const Left<Failure, List<Category>>(
          NetworkFailure('No connection to the server'),
        ),
      );
    });

    test('an expired token becomes UnauthorizedFailure', () async {
      when(() => remote.getCategories())
          .thenThrow(const UnauthorizedException());

      final result = await repository.getCategories();

      expect(result.getLeft().toNullable(), isA<UnauthorizedFailure>());
    });
  });
}
