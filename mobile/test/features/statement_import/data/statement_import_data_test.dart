import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/statement_import/data/datasources/statement_import_remote_data_source.dart';
import 'package:cash_compass/features/statement_import/data/models/statement_model.dart';
import 'package:cash_compass/features/statement_import/data/repositories/statement_import_repository_impl.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockRemoteDataSource extends Mock
    implements StatementImportRemoteDataSource {}

const previewJson = {
  'account_id': 1,
  'skipped': 2,
  'rows': [
    {
      'date': '2026-12-01',
      'amount': 450,
      'kind': 'expense',
      'note': 'Glovo order',
      'category_id': null,
      'duplicate': true,
    },
  ],
};

void main() {
  setUpAll(() => registerFallbackValue(ImportRequestModel(1, [glovo])));

  test('the preview JSON becomes the domain entity', () {
    final preview = StatementPreviewModel.fromJson(previewJson).toEntity();
    expect(preview.skipped, 2);
    expect(
      preview.rows.single,
      StatementRow(
        date: DateTime(2026, 12, 1),
        amount: 450,
        kind: TransactionKind.expense,
        note: 'Glovo order',
        categoryId: null,
        duplicate: true,
      ),
    );
  });

  test('checked rows are sent without the duplicate flag', () {
    expect(ImportRequestModel(1, [glovo]).toJson(), {
      'account_id': 1,
      'rows': [
        {
          'date': '2026-12-01',
          'amount': 450.0,
          'kind': 'expense',
          'note': 'Glovo order',
          'category_id': 1,
        },
      ],
    });
  });

  group('StatementImportRepositoryImpl', () {
    late MockRemoteDataSource remote;
    late StatementImportRepositoryImpl repository;

    setUp(() {
      remote = MockRemoteDataSource();
      repository = StatementImportRepositoryImpl(remote);
    });

    test('returns the preview as an entity', () async {
      when(() => remote.preview(1, csvFile))
          .thenAnswer((_) async => StatementPreviewModel.fromJson(previewJson));

      final result = await repository.preview(accountId: 1, file: csvFile);

      expect(result.getRight().toNullable()!.rows.single.note, 'Glovo order');
    });

    test('a rule of the server becomes ServerFailure with its text', () async {
      when(() => remote.preview(1, csvFile)).thenThrow(
        const ServerException(
          'Could not find the columns: the file needs a date and an amount',
          statusCode: 422,
        ),
      );

      final result = await repository.preview(accountId: 1, file: csvFile);

      expect(
        result,
        const Left<Failure, StatementPreview>(
          ServerFailure(
            'Could not find the columns: the file needs a date and an amount',
          ),
        ),
      );
    });

    test('confirm returns the number of created transactions', () async {
      when(() => remote.confirm(any())).thenAnswer((_) async => 3);

      final result = await repository.confirm(accountId: 1, rows: [glovo]);

      expect(result, const Right<Failure, int>(3));
    });
  });
}
