import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_categories.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_event.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_state.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'statement_import_event.dart';
export 'statement_import_state.dart';

class StatementImportBloc
    extends Bloc<StatementImportEvent, StatementImportState> {
  StatementImportBloc({
    required this._previewStatement,
    required this._confirmImport,
    required this._suggestCategories,
  }) : super(const StatementImportState()) {
    on<StatementFilePicked>(_onFilePicked);
    on<ImportRowToggled>(_onRowToggled);
    on<ImportRowCategoryChanged>(_onCategoryChanged);
    on<ImportCategoriesSuggested>(_onCategoriesSuggested);
    on<ImportConfirmed>(_onConfirmed);
    on<ImportStartedOver>((event, emit) => emit(const StatementImportState()));
  }

  final PreviewStatement _previewStatement;
  final ConfirmImport _confirmImport;
  final SuggestCategories _suggestCategories;

  Future<void> _onFilePicked(
    StatementFilePicked event,
    Emitter<StatementImportState> emit,
  ) async {
    emit(state.copyWith(status: StatementImportStatus.reading));
    final result = await _previewStatement(
      PreviewStatementParams(accountId: event.accountId, file: event.file),
    );
    switch (result) {
      case Left(value: final failure):
        emit(
          state.copyWith(
            status: StatementImportStatus.choosing,
            errorMessage: failure.message,
          ),
        );
      case Right(value: final preview):
        emit(
          StatementImportState(
            status: StatementImportStatus.checking,
            preview: preview,
            selected: {
              for (final (index, row) in preview.rows.indexed)
                if (!row.duplicate) index,
            },
          ),
        );
    }
  }

  void _onRowToggled(
    ImportRowToggled event,
    Emitter<StatementImportState> emit,
  ) {
    final selected = {...state.selected};
    if (!selected.remove(event.index)) {
      selected.add(event.index);
    }
    emit(state.copyWith(selected: selected));
  }

  void _onCategoryChanged(
    ImportRowCategoryChanged event,
    Emitter<StatementImportState> emit,
  ) {
    final preview = state.preview!;
    final rows = [...preview.rows];
    rows[event.index] = rows[event.index].withCategory(event.categoryId);
    emit(
      state.copyWith(
        preview: () => StatementPreview(
          accountId: preview.accountId,
          rows: rows,
          skipped: preview.skipped,
        ),
      ),
    );
  }

  Future<void> _onCategoriesSuggested(
    ImportCategoriesSuggested event,
    Emitter<StatementImportState> emit,
  ) async {
    emit(state.copyWith(suggesting: true));
    final found = <int, int>{};
    AssistantSource? source;
    String? error;

    for (final kind in [TransactionKind.expense, TransactionKind.income]) {
      final indexes = [
        for (final (index, row) in state.rows.indexed)
          if (row.kind == kind && row.categoryId == null) index,
      ].take(maxNotesPerRequest).toList();
      if (indexes.isEmpty) {
        continue;
      }
      final result = await _suggestCategories(
        SuggestCategoriesParams(
          kind: kind,
          notes: [for (final index in indexes) state.rows[index].note],
        ),
      );
      switch (result) {
        case Left(value: final failure):
          error = failure.message;
        case Right(value: final suggestions):
          if (source != AssistantSource.claude) {
            source = suggestions.source;
          }
          for (final (position, index) in indexes.indexed) {
            final categoryId = suggestions.categoryIds.elementAtOrNull(
              position,
            );
            if (categoryId != null) {
              found[index] = categoryId;
            }
          }
      }
    }

    final preview = state.preview;
    if (!state.suggesting || preview == null) {
      return;
    }
    final rows = [
      for (final (index, row) in preview.rows.indexed)
        row.categoryId == null && found.containsKey(index)
            ? row.withCategory(found[index]!)
            : row,
    ];
    emit(
      state.copyWith(
        preview: () => StatementPreview(
          accountId: preview.accountId,
          rows: rows,
          skipped: preview.skipped,
        ),
        suggesting: false,
        suggestedBy: source,
        errorMessage: error,
      ),
    );
  }

  Future<void> _onConfirmed(
    ImportConfirmed event,
    Emitter<StatementImportState> emit,
  ) async {
    emit(state.copyWith(status: StatementImportStatus.saving));
    final result = await _confirmImport(
      ConfirmImportParams(
        accountId: state.preview!.accountId,
        rows: state.selectedRows,
      ),
    );
    switch (result) {
      case Left(value: final failure):
        emit(
          state.copyWith(
            status: StatementImportStatus.checking,
            errorMessage: failure.message,
          ),
        );
      case Right(value: final created):
        emit(
          state.copyWith(
            status: StatementImportStatus.done,
            createdCount: created,
          ),
        );
    }
  }
}
