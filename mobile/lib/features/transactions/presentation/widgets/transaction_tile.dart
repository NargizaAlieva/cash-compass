import 'package:cash_compass/core/ui/category_style.dart';
import 'package:cash_compass/core/ui/formatters.dart';
import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _incomeColor = Color(0xFF2E7D32);

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final Transaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accounts = context.select((AccountsBloc bloc) => bloc.state.accounts);
    final categories =
        context.select((CategoriesBloc bloc) => bloc.state.categories);

    String accountName(int? id) =>
        accounts.where((a) => a.id == id).firstOrNull?.name ?? '?';
    final category =
        categories.where((c) => c.id == transaction.categoryId).firstOrNull;

    final IconData icon;
    final Color iconColor;
    final String title;
    final String details;
    final String amountText;
    final Color? amountColor;

    switch (transaction.kind) {
      case TransactionKind.transfer:
        icon = Icons.swap_horiz;
        iconColor = theme.colorScheme.primary;
        title = 'Transfer';
        details =
            '${accountName(transaction.accountId)} → ${accountName(transaction.toAccountId)}';
        amountText = formatMoney(transaction.amount);
        amountColor = null;
      case TransactionKind.expense:
      case TransactionKind.income:
        final isIncome = transaction.kind == TransactionKind.income;
        icon = iconFromName(category?.icon ?? 'category');
        iconColor = category == null
            ? theme.colorScheme.outline
            : colorFromHex(category.color);
        title = category?.name ?? 'No category';
        details = accountName(transaction.accountId);
        amountText = '${isIncome ? '+' : '−'}${formatMoney(transaction.amount)}';
        amountColor = isIncome ? _incomeColor : theme.colorScheme.error;
    }

    final note = transaction.note.isEmpty
        ? details
        : '$details · ${transaction.note}';
    final subtitle = switch (transaction) {
      Transaction(syncError: final error?) => 'Not saved: $error',
      Transaction(isPending: true) => 'Not sent yet · $note',
      _ => note,
    };

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: iconColor.withValues(alpha: 0.15),
        child: Icon(icon, color: iconColor),
      ),
      title: Row(
        children: [
          Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
          if (transaction.recurringPaymentId != null)
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Tooltip(
                message: 'Regular payment',
                child: Icon(Icons.repeat, size: 16),
              ),
            ),
          if (transaction.isPending)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Tooltip(
                message: transaction.syncError == null
                    ? 'Waiting to be sent'
                    : 'Not saved: tap to fix',
                child: Icon(
                  transaction.syncError == null
                      ? Icons.cloud_upload_outlined
                      : Icons.error_outline,
                  size: 16,
                  color: transaction.syncError == null
                      ? theme.colorScheme.outline
                      : theme.colorScheme.error,
                ),
              ),
            ),
          if (transaction.isImpulsive)
            const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Tooltip(
                message: 'Impulse purchase',
                child: Icon(Icons.bolt, size: 16, color: Colors.amber),
              ),
            ),
        ],
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: transaction.syncError == null
            ? null
            : TextStyle(color: theme.colorScheme.error),
      ),
      trailing: Text(
        amountText,
        style: theme.textTheme.titleMedium?.copyWith(color: amountColor),
      ),
    );
  }
}