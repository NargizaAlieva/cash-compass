import 'package:cash_compass/core/ui/formatters.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/assistant/presentation/widgets/ai_source_label.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/statement_import/presentation/widgets/statement_row_tile.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

typedef PickStatementFile = Future<StatementFile?> Function();

Future<StatementFile?> pickCsvFile() async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['csv'],
  );
  if (file == null) {
    return null;
  }
  return StatementFile(name: file.name, bytes: await file.readAsBytes());
}

class StatementImportScreen extends StatefulWidget {
  const StatementImportScreen({
    super.key,
    required this.accounts,
    required this.categories,
    this.pickFile = pickCsvFile,
  });

  final List<Account> accounts;
  final List<Category> categories;

  final PickStatementFile pickFile;

  @override
  State<StatementImportScreen> createState() => _StatementImportScreenState();
}

class _StatementImportScreenState extends State<StatementImportScreen> {
  late int _accountId = widget.accounts.first.id;

  Future<void> _chooseFile() async {
    final bloc = context.read<StatementImportBloc>();
    final file = await widget.pickFile();
    if (file != null) {
      bloc.add(StatementFilePicked(accountId: _accountId, file: file));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StatementImportBloc, StatementImportState>(
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.errorMessage != null) {
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
        if (state.status == StatementImportStatus.done) {
          context.read<TransactionsBloc>().add(const TransactionsImported());
          messenger.showSnackBar(
            SnackBar(
              content: Text('Imported ${state.createdCount} transactions'),
            ),
          );
          context.pop();
        }
      },
      builder: (context, state) {
        final checking =
            state.status == StatementImportStatus.checking ||
            state.status == StatementImportStatus.saving;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Import statement'),
            actions: [
              if (checking)
                IconButton(
                  tooltip: 'Choose another file',
                  icon: const Icon(Icons.restart_alt),
                  onPressed: () => context.read<StatementImportBloc>().add(
                    const ImportStartedOver(),
                  ),
                ),
            ],
          ),
          body: checking
              ? _RowsList(state: state, categories: widget.categories)
              : _chooser(state),
          bottomNavigationBar: checking ? _SaveBar(state: state) : null,
        );
      },
    );
  }

  Widget _chooser(StatementImportState state) {
    final reading = state.status == StatementImportStatus.reading;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Export a statement from your bank app as a CSV file. '
          'You will see every line before anything is saved: '
          'fix the categories and leave out the lines you already added.',
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: _accountId,
          decoration: const InputDecoration(labelText: 'Account'),
          items: [
            for (final account in widget.accounts)
              DropdownMenuItem(value: account.id, child: Text(account.name)),
          ],
          onChanged: reading
              ? null
              : (value) => setState(() => _accountId = value!),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: reading ? null : _chooseFile,
          icon: reading
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file),
          label: Text(reading ? 'Reading the file...' : 'Choose CSV file'),
        ),
      ],
    );
  }
}

class _RowsList extends StatelessWidget {
  const _RowsList({required this.state, required this.categories});

  final StatementImportState state;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final skipped = state.preview!.skipped;
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            '${state.rows.length} lines found'
            '${skipped > 0 ? ', $skipped skipped (titles, totals)' : ''}. '
            'Lines marked as possible duplicates are not checked.',
          ),
        ),
        if (state.hasRowsWithoutCategory || state.suggestedBy != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (state.hasRowsWithoutCategory)
                  OutlinedButton.icon(
                    onPressed:
                        state.suggesting ||
                            state.status != StatementImportStatus.checking
                        ? null
                        : () => context.read<StatementImportBloc>().add(
                            const ImportCategoriesSuggested(),
                          ),
                    icon: state.suggesting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      state.suggesting
                          ? 'Choosing categories...'
                          : 'Suggest categories',
                    ),
                  ),
                if (state.suggestedBy != null)
                  AiSourceLabel(state.suggestedBy!),
              ],
            ),
          ),
        for (final (index, row) in state.rows.indexed)
          StatementRowTile(
            row: row,
            selected: state.selected.contains(index),
            categories: categories,
            enabled: state.status == StatementImportStatus.checking,
            onToggled: () => context.read<StatementImportBloc>().add(
              ImportRowToggled(index),
            ),
            onCategoryChanged: (categoryId) => context
                .read<StatementImportBloc>()
                .add(ImportRowCategoryChanged(index, categoryId)),
          ),
      ],
    );
  }
}

class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.state});

  final StatementImportState state;

  @override
  Widget build(BuildContext context) {
    final rows = state.selectedRows;
    final saving = state.status == StatementImportStatus.saving;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: rows.isEmpty || saving
              ? null
              : () => context.read<StatementImportBloc>().add(
                  const ImportConfirmed(),
                ),
          child: Text(
            saving
                ? 'Saving...'
                : 'Import ${rows.length} of ${state.rows.length} '
                      '(${formatMoney(_net(rows))})',
          ),
        ),
      ),
    );
  }

  static double _net(List<StatementRow> rows) => rows.fold(
    0,
    (sum, row) => row.kind == TransactionKind.income
        ? sum + row.amount
        : sum - row.amount,
  );
}
