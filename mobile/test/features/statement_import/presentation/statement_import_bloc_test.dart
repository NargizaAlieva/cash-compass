import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockPreviewStatement extends Mock implements PreviewStatement {}

class MockConfirmImport extends Mock implements ConfirmImport {}

void main() {
  late MockPreviewStatement previewStatement;
  late MockConfirmImport confirmImport;

  setUpAll(() {
    registerFallbackValue(
      const PreviewStatementParams(accountId: 1, file: csvFile),
    );
    registerFallbackValue(const ConfirmImportParams(accountId: 1, rows: []));
  });

  setUp(() {
    previewStatement = MockPreviewStatement();
    confirmImport = MockConfirmImport();
  });

  StatementImportBloc buildBloc() => StatementImportBloc(
    previewStatement: previewStatement,
    confirmImport: confirmImport,
  );

  final checking = StatementImportState(
    status: StatementImportStatus.checking,
    preview: preview,
    selected: const {0, 2},
  );

  blocTest<StatementImportBloc, StatementImportState>(
    'a picked file is read and duplicates start unchecked',
    build: () {
      when(() => previewStatement(any()))
          .thenAnswer((_) async => Right(preview));
      return buildBloc();
    },
    act: (bloc) =>
        bloc.add(const StatementFilePicked(accountId: 1, file: csvFile)),
    expect: () => [
      const StatementImportState(status: StatementImportStatus.reading),
      checking,
    ],
  );

  blocTest<StatementImportBloc, StatementImportState>(
    'a file the server cannot read lets the user choose again',
    build: () {
      when(() => previewStatement(any())).thenAnswer(
        (_) async => const Left(ServerFailure('No transactions were found')),
      );
      return buildBloc();
    },
    act: (bloc) =>
        bloc.add(const StatementFilePicked(accountId: 1, file: csvFile)),
    expect: () => [
      const StatementImportState(status: StatementImportStatus.reading),
      const StatementImportState(errorMessage: 'No transactions were found'),
    ],
  );

  blocTest<StatementImportBloc, StatementImportState>(
    'rows can be ticked, unticked and get another category',
    build: buildBloc,
    seed: () => checking,
    act: (bloc) => bloc
      ..add(const ImportRowToggled(0))
      ..add(const ImportRowToggled(1))
      ..add(const ImportRowCategoryChanged(2, 5)),
    verify: (bloc) {
      expect(bloc.state.selected, {1, 2});
      expect(bloc.state.selectedRows.last.categoryId, 5);
    },
  );

  blocTest<StatementImportBloc, StatementImportState>(
    'confirm sends only the checked rows',
    build: () {
      when(() => confirmImport(any())).thenAnswer((_) async => const Right(2));
      return buildBloc();
    },
    seed: () => checking,
    act: (bloc) => bloc
      ..add(const ImportRowCategoryChanged(2, 5))
      ..add(const ImportConfirmed()),
    skip: 1,
    expect: () => [
      isA<StatementImportState>().having(
        (s) => s.status,
        'status',
        StatementImportStatus.saving,
      ),
      isA<StatementImportState>()
          .having((s) => s.status, 'status', StatementImportStatus.done)
          .having((s) => s.createdCount, 'createdCount', 2),
    ],
    verify: (_) {
      final params =
          verify(() => confirmImport(captureAny())).captured.single
              as ConfirmImportParams;
      expect(params.rows, [glovo, unknownShop.withCategory(5)]);
    },
  );

  blocTest<StatementImportBloc, StatementImportState>(
    'a broken rule keeps the rows on the screen',
    build: () {
      when(() => confirmImport(any())).thenAnswer(
        (_) async => const Left(
          ValidationFailure('Choose a category for every checked row'),
        ),
      );
      return buildBloc();
    },
    seed: () => checking,
    act: (bloc) => bloc.add(const ImportConfirmed()),
    expect: () => [
      checking.copyWith(status: StatementImportStatus.saving),
      checking.copyWith(
        errorMessage: 'Choose a category for every checked row',
      ),
    ],
  );
}
