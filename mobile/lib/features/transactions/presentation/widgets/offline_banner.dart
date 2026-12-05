import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  static String? message(TransactionsState state) {
    final pending = state.pendingCount;
    final failed = state.failedCount;
    final waiting = pending - failed;
    final parts = [
      if (state.isOffline) 'Offline: showing data from the last time.',
      if (waiting > 0)
        '$waiting ${_transactions(waiting)} will be sent '
            '${state.isOffline ? 'when you are back online' : 'soon'}.',
      if (failed > 0)
        '$failed ${_transactions(failed)} could not be saved: tap to fix.',
    ];
    return parts.isEmpty ? null : parts.join(' ');
  }

  static String _transactions(int count) =>
      count == 1 ? 'transaction' : 'transactions';

  @override
  Widget build(BuildContext context) {
    final text = context.select((TransactionsBloc bloc) => message(bloc.state));
    if (text == null) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: colors.onSecondaryContainer),
              ),
            ),
            TextButton(
              onPressed: () => context.read<TransactionsBloc>().add(
                const TransactionsRequested(),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
