import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:equatable/equatable.dart';

sealed class StatementImportEvent extends Equatable {
  const StatementImportEvent();

  @override
  List<Object?> get props => [];
}

final class StatementFilePicked extends StatementImportEvent {
  const StatementFilePicked({required this.accountId, required this.file});

  final int accountId;
  final StatementFile file;

  @override
  List<Object?> get props => [accountId, file];
}

final class ImportRowToggled extends StatementImportEvent {
  const ImportRowToggled(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class ImportRowCategoryChanged extends StatementImportEvent {
  const ImportRowCategoryChanged(this.index, this.categoryId);

  final int index;
  final int categoryId;

  @override
  List<Object?> get props => [index, categoryId];
}

final class ImportConfirmed extends StatementImportEvent {
  const ImportConfirmed();
}

final class ImportStartedOver extends StatementImportEvent {
  const ImportStartedOver();
}

final class ImportCategoriesSuggested extends StatementImportEvent {
  const ImportCategoriesSuggested();
}
