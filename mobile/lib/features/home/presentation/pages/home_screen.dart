import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/accounts/presentation/widgets/total_balance_card.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/features/transactions/presentation/pages/open_transaction_form.dart';
import 'package:cash_compass/features/transactions/presentation/widgets/offline_banner.dart';
import 'package:cash_compass/features/transactions/presentation/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cash_compass/features/budgets/presentation/widgets/budget_alerts_card.dart';
import 'package:cash_compass/features/stipend/presentation/widgets/stipend_card.dart';
import 'package:go_router/go_router.dart';
import 'package:cash_compass/router/app_routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openAccounts(BuildContext context) => context.go(AppRoutes.accounts);

  @override
  Widget build(BuildContext context) {
    final name = context.select((AuthBloc bloc) => bloc.state.user?.name);
    final total = context.select(
      (AccountsBloc bloc) => bloc.state.totalBalance,
    );
    final recent = context.select(
      (TransactionsBloc bloc) => bloc.state.transactions.take(5).toList(),
    );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('CashCompass')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add transaction',
        onPressed: () => openTransactionForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          const OfflineBanner(),
          Text('Hello, ${name ?? ''}!', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 16),
          const StipendCard(),
          const SizedBox(height: 8),
          TotalBalanceCard(total: total, onTap: () => _openAccounts(context)),
          const SizedBox(height: 8),
          const BudgetAlertsCard(),
          const SizedBox(height: 16),
          Text('Recent transactions', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No transactions yet. Tap + to add your first one.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final transaction in recent)
            TransactionTile(
              transaction: transaction,
              onTap: () =>
                  openTransactionForm(context, transaction: transaction),
            ),
        ],
      ),
    );
  }
}
