import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/repositories/statement_import_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

const maxStatementBytes = 1000000;

class PreviewStatementParams extends Equatable {
  const PreviewStatementParams({required this.accountId, required this.file});

  final int accountId;
  final StatementFile file;

  @override
  List<Object?> get props => [accountId, file];
}

class PreviewStatement
    extends UseCase<StatementPreview, PreviewStatementParams> {
  const PreviewStatement(this._repository);

  final StatementImportRepository _repository;

  @override
  Future<Either<Failure, StatementPreview>> call(
    PreviewStatementParams params,
  ) async {
    final file = params.file;
    if (!file.name.toLowerCase().endsWith('.csv')) {
      return const Left(
        ValidationFailure('Choose a CSV file: export it from your bank app'),
      );
    }
    if (file.bytes.isEmpty) {
      return const Left(ValidationFailure('The file is empty'));
    }
    if (file.bytes.length > maxStatementBytes) {
      return const Left(
        ValidationFailure('The file is too large: at most 1 MB'),
      );
    }
    return _repository.preview(accountId: params.accountId, file: file);
  }
}
