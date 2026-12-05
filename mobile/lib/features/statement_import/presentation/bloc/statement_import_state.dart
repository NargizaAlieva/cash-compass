import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:equatable/equatable.dart';

enum StatementImportStatus { choosing, reading, checking, saving, done }

class StatementImportState extends Equatable {
  const StatementImportState({
    this.status = StatementImportStatus.choosing,
    this.preview,
    this.selected = const {},
    this.createdCount = 0,
    this.errorMessage,
    this.suggesting = false,
    this.suggestedBy,
  });

  final StatementImportStatus status;

  final StatementPreview? preview;

  final Set<int> selected;

  final int createdCount;

  final String? errorMessage;

  final bool suggesting;

  final AssistantSource? suggestedBy;

  bool get hasRowsWithoutCategory =>
      rows.any((row) => row.categoryId == null);

  List<StatementRow> get rows => preview?.rows ?? const [];

  List<StatementRow> get selectedRows => [
    for (final (index, row) in rows.indexed)
      if (selected.contains(index)) row,
  ];

  StatementImportState copyWith({
    StatementImportStatus? status,
    StatementPreview? Function()? preview,
    Set<int>? selected,
    int? createdCount,
    String? errorMessage,
    bool? suggesting,
    AssistantSource? suggestedBy,
  }) {
    return StatementImportState(
      status: status ?? this.status,
      preview: preview != null ? preview() : this.preview,
      selected: selected ?? this.selected,
      createdCount: createdCount ?? this.createdCount,
      errorMessage: errorMessage,
      suggesting: suggesting ?? this.suggesting,
      suggestedBy: suggestedBy ?? this.suggestedBy,
    );
  }

  @override
  List<Object?> get props => [
    status,
    preview,
    selected,
    createdCount,
    errorMessage,
    suggesting,
    suggestedBy,
  ];
}
