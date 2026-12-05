import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/presentation/widgets/ai_source_label.dart';
import 'package:cash_compass/features/transactions/presentation/pages/open_transaction_form.dart';
import 'package:cash_compass/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Future<void> openQuickAdd(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final suggestion = await context.push<TransactionSuggestion>(
    AppRoutes.quickAdd,
  );
  if (suggestion == null || !context.mounted) {
    return;
  }
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        'Filled ${AiSourceLabel.text(suggestion.source)}: '
        'check it and tap Save',
      ),
    ),
  );
  await openTransactionForm(context, prefill: suggestion.toPrefill());
}
