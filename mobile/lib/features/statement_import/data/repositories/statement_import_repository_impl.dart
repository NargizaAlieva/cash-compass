import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/statement_import/data/datasources/statement_import_remote_data_source.dart';
import 'package:cash_compass/features/statement_import/data/models/statement_model.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/repositories/statement_import_repository.dart';
import 'package:fpdart/fpdart.dart';

class StatementImportRepositoryImpl implements StatementImportRepository {
  const StatementImportRepositoryImpl(this._remote);

  final StatementImportRemoteDataSource _remote;

  @override
  Future<Either<Failure, StatementPreview>> preview({
    required int accountId,
    required StatementFile file,
  }) => guardApiCall(() async {
    final model = await _remote.preview(accountId, file);
    return model.toEntity();
  });

  @override
  Future<Either<Failure, int>> confirm({
    required int accountId,
    required List<StatementRow> rows,
  }) =>
      guardApiCall(() => _remote.confirm(ImportRequestModel(accountId, rows)));
}
