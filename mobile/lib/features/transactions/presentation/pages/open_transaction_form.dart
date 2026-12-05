import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction_prefill.dart';
import 'package:cash_compass/features/transactions/presentation/pages/transaction_form_screen.dart';
import 'package:cash_compass/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Opens the transaction form and sends the result to [TransactionsBloc].
/// Pass [transaction] to edit it, or nothing to add a new one.
/// [prefill] fills a new transaction, e.g. from quick add.
///
/// Used from Home and from History: the form opens inside the current tab,
/// e.g. `/home/transaction/new` or `/history/transaction/42`.
Future<void> openTransactionForm(
  BuildContext context, {
  Transaction? transaction,
  TransactionPrefill? prefill,
}) async {
  final transactionsBloc = context.read<TransactionsBloc>();
  if (context.read<AccountsBloc>().state.accounts.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Add an account first: tap the balance card on Home'),
      ),
    );
    return;
  }

  final tab = GoRouterState.of(context).uri.pathSegments.first;
  final result = await context.push<TransactionFormResult>(
    AppRoutes.transaction(tab, id: transaction?.id),
    extra: transaction == null ? prefill : null,
  );
  if (result == null) {
    return;
  }

  if (result.delete) {
    transactionsBloc.add(TransactionDeleted(transaction!.id));
  } else if (transaction == null) {
    transactionsBloc.add(TransactionAdded(result.draft!));
  } else {
    transactionsBloc.add(TransactionUpdated(transaction.id, result.draft!));
  }
}
