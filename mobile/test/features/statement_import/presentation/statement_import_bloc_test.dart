import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_categories.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockPreviewStatement extends Mock implements PreviewStatement {}

class MockConfirmImport extends Mock implements ConfirmImport {}

class MockSuggestCategories extends Mock implements SuggestCategories {}

void main() {
  late MockPreviewStatement previewStatement;
  late MockConfirmImport confirmImport;
  late MockSuggestCategories suggestCategories;

  setUpAll(() {
    registerFallbackValue(
      const PreviewStatementParams(accountId: 1, file: csvFile),
    );
    registerFallbackValue(const ConfirmImportParams(accountId: 1, rows: []));
    registerFallbackValue(
      const SuggestCategoriesParams(kind: TransactionKind.expense, notes: []),
    );
  });

  setUp(() {
    previewStatement = MockPreviewStatement();
    confirmImport = MockConfirmImport();
    suggestCategories = MockSuggestCategories();
  });

  StatementImportBloc buildBloc() => StatementImportBloc(
    previewStatement: previewStatement,
    confirmImport: confirmImport,
    suggestCategories: suggestCategories,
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

  blocTest<StatementImportBloc, StatementImportState>(
    'the assistant fills only the rows without a category',
    build: () {
      when(() => suggestCategories(any())).thenAnswer(
        (_) async => const Right(
          CategorySuggestions(categoryIds: [5], source: AssistantSource.claude),
        ),
      );
      return buildBloc();
    },
    seed: () => checking,
    act: (bloc) => bloc.add(const ImportCategoriesSuggested()),
    expect: () => [
      checking.copyWith(suggesting: true),
      checking.copyWith(
        preview: () => StatementPreview(
          accountId: 1,
          rows: [glovo, stipendRow, unknownShop.withCategory(5)],
          skipped: 1,
        ),
        suggestedBy: AssistantSource.claude,
      ),
    ],
    verify: (_) {
      final asked = verify(() => suggestCategories(captureAny())).captured;
      expect(asked, [
        const SuggestCategoriesParams(
          kind: TransactionKind.expense,
          notes: ['Unknown shop'],
        ),
      ]);
    },
  );

  blocTest<StatementImportBloc, StatementImportState>(
    'when the assistant fails the rows stay and the error is shown',
    build: () {
      when(() => suggestCategories(any())).thenAnswer(
        (_) async => const Left(NetworkFailure('No internet connection')),
      );
      return buildBloc();
    },
    seed: () => checking,
    act: (bloc) => bloc.add(const ImportCategoriesSuggested()),
    expect: () => [
      checking.copyWith(suggesting: true),
      checking.copyWith(errorMessage: 'No internet connection'),
    ],
  );
}
