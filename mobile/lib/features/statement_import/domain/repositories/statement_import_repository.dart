import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:fpdart/fpdart.dart';

abstract class StatementImportRepository {
  Future<Either<Failure, StatementPreview>> preview({
    required int accountId,
    required StatementFile file,
  });

  Future<Either<Failure, int>> confirm({
    required int accountId,
    required List<StatementRow> rows,
  });
}
