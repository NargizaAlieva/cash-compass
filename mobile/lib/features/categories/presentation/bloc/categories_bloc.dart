import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/categories/domain/usecases/add_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/delete_category.dart';
import 'package:cash_compass/features/categories/domain/usecases/get_categories.dart';
import 'package:cash_compass/features/categories/domain/usecases/update_category.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_event.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'categories_event.dart';
export 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc({
    required this._getCategories,
    required this._addCategory,
    required this._updateCategory,
    required this._deleteCategory,
  }) : super(const CategoriesState()) {
    on<CategoriesRequested>(_onRequested);
    on<CategoryAdded>(
      (event, emit) => _changeAndReload(
        emit,
        _addCategory(
          AddCategoryParams(
            name: event.name,
            kind: event.kind,
            icon: event.icon,
            color: event.color,
          ),
        ),
      ),
    );
    on<CategoryUpdated>(
      (event, emit) => _changeAndReload(
        emit,
        _updateCategory(
          UpdateCategoryParams(
            id: event.id,
            name: event.name,
            icon: event.icon,
            color: event.color,
          ),
        ),
      ),
    );
    on<CategoryDeleted>(
      (event, emit) => _changeAndReload(emit, _deleteCategory(event.id)),
    );
  }

  final GetCategories _getCategories;
  final AddCategory _addCategory;
  final UpdateCategory _updateCategory;
  final DeleteCategory _deleteCategory;

  Future<void> _onRequested(
    CategoriesRequested event,
    Emitter<CategoriesState> emit,
  ) async {
    emit(state.copyWith(status: CategoriesStatus.loading));
    await _load(emit);
  }

  Future<void> _changeAndReload(
    Emitter<CategoriesState> emit,
    Future<Either<Failure, Unit>> change,
  ) async {
    emit(state.copyWith());
    switch (await change) {
      case Left(value: final failure):
        emit(state.copyWith(errorMessage: failure.message));
      case Right():
        await _load(emit);
    }
  }

  Future<void> _load(Emitter<CategoriesState> emit) async {
    final result = await _getCategories(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: CategoriesStatus.failure,
          errorMessage: failure.message,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          status: CategoriesStatus.success,
          categories: categories,
        ),
      ),
    );
  }
}
