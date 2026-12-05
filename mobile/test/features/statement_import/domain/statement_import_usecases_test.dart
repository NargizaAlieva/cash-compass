import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/repositories/statement_import_repository.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockStatementImportRepository extends Mock
    implements StatementImportRepository {}

void main() {
  late MockStatementImportRepository repository;

  setUpAll(() => registerFallbackValue(csvFile));
  setUp(() => repository = MockStatementImportRepository());

  group('PreviewStatement', () {
    Future<Failure?> failureFor(StatementFile file) async =>
        (await PreviewStatement(repository)(
          PreviewStatementParams(accountId: 1, file: file),
        )).getLeft().toNullable();

    test('a CSV file is sent to the server', () async {
      when(() => repository.preview(accountId: 1, file: csvFile))
          .thenAnswer((_) async => Right(preview));

      final result = await PreviewStatement(repository)(
        const PreviewStatementParams(accountId: 1, file: csvFile),
      );

      expect(result, Right<Failure, StatementPreview>(preview));
    });

    test('other files are stopped before the upload', () async {
      expect(
        await failureFor(const StatementFile(name: 'scan.pdf', bytes: [1])),
        const ValidationFailure(
          'Choose a CSV file: export it from your bank app',
        ),
      );
      expect(
        await failureFor(const StatementFile(name: 'a.csv', bytes: [])),
        const ValidationFailure('The file is empty'),
      );
      expect(
        await failureFor(
          StatementFile(name: 'a.csv', bytes: List.filled(1000001, 0)),
        ),
        const ValidationFailure('The file is too large: at most 1 MB'),
      );
      verifyNever(
        () => repository.preview(
          accountId: any(named: 'accountId'),
          file: any(named: 'file'),
        ),
      );
    });
  });

  group('ConfirmImport', () {
    test('saves the rows and returns how many were created', () async {
      when(() => repository.confirm(accountId: 1, rows: [glovo]))
          .thenAnswer((_) async => const Right(1));

      final result = await ConfirmImport(repository)(
        ConfirmImportParams(accountId: 1, rows: [glovo]),
      );

      expect(result, const Right<Failure, int>(1));
    });

    test('needs at least one row and a category in every row', () async {
      final confirm = ConfirmImport(repository);
      expect(
        (await confirm(const ConfirmImportParams(accountId: 1, rows: [])))
            .getLeft()
            .toNullable(),
        const ValidationFailure('Choose at least one row'),
      );
      expect(
        (await confirm(
          ConfirmImportParams(accountId: 1, rows: [glovo, unknownShop]),
        )).getLeft().toNullable(),
        const ValidationFailure('Choose a category for every checked row'),
      );
    });
  });
}
