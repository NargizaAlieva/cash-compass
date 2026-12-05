import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/repositories/statement_import_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class ConfirmImportParams extends Equatable {
  const ConfirmImportParams({required this.accountId, required this.rows});

  final int accountId;
  final List<StatementRow> rows;

  @override
  List<Object?> get props => [accountId, rows];
}

class ConfirmImport extends UseCase<int, ConfirmImportParams> {
  const ConfirmImport(this._repository);

  final StatementImportRepository _repository;

  @override
  Future<Either<Failure, int>> call(ConfirmImportParams params) async {
    if (params.rows.isEmpty) {
      return const Left(ValidationFailure('Choose at least one row'));
    }
    if (params.rows.any((row) => row.categoryId == null)) {
      return const Left(
        ValidationFailure('Choose a category for every checked row'),
      );
    }
    return _repository.confirm(accountId: params.accountId, rows: params.rows);
  }
}
