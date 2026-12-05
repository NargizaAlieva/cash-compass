import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_event.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'statement_import_event.dart';
export 'statement_import_state.dart';

class StatementImportBloc
    extends Bloc<StatementImportEvent, StatementImportState> {
  StatementImportBloc({
    required this._previewStatement,
    required this._confirmImport,
  }) : super(const StatementImportState()) {
    on<StatementFilePicked>(_onFilePicked);
    on<ImportRowToggled>(_onRowToggled);
    on<ImportRowCategoryChanged>(_onCategoryChanged);
    on<ImportConfirmed>(_onConfirmed);
    on<ImportStartedOver>((event, emit) => emit(const StatementImportState()));
  }

  final PreviewStatement _previewStatement;
  final ConfirmImport _confirmImport;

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
