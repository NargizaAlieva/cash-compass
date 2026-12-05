import 'package:cash_compass/core/ui/error_view.dart';
import 'package:cash_compass/core/ui/formatters.dart';
import 'package:cash_compass/features/assistant/presentation/pages/open_quick_add.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/presentation/pages/open_transaction_form.dart';
import 'package:cash_compass/features/transactions/presentation/widgets/offline_banner.dart';
import 'package:cash_compass/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:cash_compass/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            tooltip: 'Quick add',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => openQuickAdd(context),
          ),
          IconButton(
            tooltip: 'Import statement',
            icon: const Icon(Icons.upload_file),
            onPressed: () => context.push(AppRoutes.statementImport),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openTransactionForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: BlocConsumer<TransactionsBloc, TransactionsState>(
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            previous.errorMessage != current.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        },
        builder: (context, state) {
          final nothingLoadedYet = state.transactions.isEmpty;

          if (state.status == TransactionsStatus.initial ||
              (state.status == TransactionsStatus.loading &&
                  nothingLoadedYet)) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == TransactionsStatus.failure && nothingLoadedYet) {
            return ErrorView(
              message: state.errorMessage ?? 'Could not load transactions',
              onRetry: () => context.read<TransactionsBloc>().add(
                const TransactionsRequested(),
              ),
            );
          }

          final visible = state.visibleTransactions;
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: OfflineBanner(),
              ),
              _KindFilter(selected: state.kindFilter),
              Expanded(
                child: visible.isEmpty
                    ? const Center(
                        child: Text(
                          'No transactions yet.\nTap "Add" to record one.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () {
                          final bloc = context.read<TransactionsBloc>()
                            ..add(const TransactionsRequested());
                          return bloc.stream.firstWhere(
                            (s) => s.status != TransactionsStatus.loading,
                          );
                        },
                        child: _GroupedByDay(transactions: visible),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KindFilter extends StatelessWidget {
  const _KindFilter({required this.selected});

  final TransactionKind? selected;

  static const _options = <(String, TransactionKind?)>[
    ('All', null),
    ('Expenses', TransactionKind.expense),
    ('Income', TransactionKind.income),
    ('Transfers', TransactionKind.transfer),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final (label, kind) in _options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: selected == kind,
                onSelected: (_) => context.read<TransactionsBloc>().add(
                  TransactionsFilterChanged(kind),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupedByDay extends StatelessWidget {
  const _GroupedByDay({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final headerStyle = Theme.of(context).textTheme.labelLarge;
    final children = <Widget>[];
    DateTime? currentDay;

    for (final transaction in transactions) {
      if (transaction.date != currentDay) {
        currentDay = transaction.date;
        children.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(formatDay(transaction.date), style: headerStyle),
          ),
        );
      }
      children.add(
        TransactionTile(
          transaction: transaction,
          onTap: () => openTransactionForm(context, transaction: transaction),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: children,
    );
  }
}
